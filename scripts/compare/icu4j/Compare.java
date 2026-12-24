import com.ibm.icu.lang.UCharacter;
import com.ibm.icu.text.BreakIterator;
import com.ibm.icu.text.RuleBasedBreakIterator;
import com.ibm.icu.util.BytesTrie;
import com.ibm.icu.util.ULocale;
import com.ibm.icu.util.VersionInfo;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.PrintStream;
import java.lang.reflect.Field;
import java.lang.reflect.Method;
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeSet;

/**
 * Finds word and line boundaries with ICU4J, for UnicodeDictionaryComparison.
 * See docs/dictionaries.md.
 *
 * <pre>
 *   java -cp icu4j-79.1.jar Compare.java --check
 *   java -cp icu4j-79.1.jar Compare.java --dictionaries data/icu-79.1
 *   java -cp icu4j-79.1.jar Compare.java &lt; strings.txt &gt; answers.txt
 * </pre>
 *
 * A line of strings.txt has a letter and the code points of a string in
 * hexadecimal. W asks for words and L for lines, as ICU4J finds them. A locale
 * can follow, as in W:th; without one it is the root locale. V and M ask for the
 * same without the dictionaries for Chinese and Japanese and for
 * Burmese, and with the word rules of UAX #29 for those characters. U asks for
 * the index of each code point after the first, to check the indices alone.
 *
 * The answer has the indices of the boundaries after the first. They count code
 * points from 1, as Pharo does, and not the UTF-16 units of Java.
 */
public class Compare {

    static final String[] LOCALES = {"th", "lo", "km"};
    static final Map<String, String> ENGINES =
            Map.of("th", "ThaiBreakEngine", "lo", "LaoBreakEngine", "km", "KhmerBreakEngine");
    static final Map<String, String> SAMPLES =
            Map.of("th", "ภาษาไทยง่าย", "lo", "ພາສາລາວງ່າຍ", "km", "ភាសាខ្មែរងាយ");

    public static void main(String[] arguments) throws Exception {
        if (arguments.length == 1 && arguments[0].equals("--check")) check();
        else if (arguments.length == 2 && arguments[0].equals("--dictionaries")) checkDictionaries(Path.of(arguments[1]));
        else if (arguments.length == 0) answer();
        else throw new IllegalArgumentException("See the comment of this class.");
    }

    static void answer() throws IOException {
        Map<String, BreakIterator> iterators = new HashMap<>();
        BufferedReader in = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.US_ASCII));
        try (PrintStream out = new PrintStream(System.out, false, StandardCharsets.US_ASCII)) {
            for (String line; (line = in.readLine()) != null; ) {
                String[] fields = line.trim().split(" ");
                StringBuilder text = new StringBuilder();
                for (int i = 1; i < fields.length; i++) text.appendCodePoint(Integer.parseInt(fields[i], 16));
                out.print(fields[0].equals("U")
                        ? indices(text.toString(), codePointOffsets(text.toString()))
                        : boundaries(iterators.computeIfAbsent(fields[0], Compare::iteratorFor), text.toString()));
                out.print('\n');
            }
        }
    }

    static BreakIterator iteratorFor(String kind) {
        ULocale locale = kind.length() == 1 ? ULocale.ROOT : new ULocale(kind.substring(2));
        return switch (kind.charAt(0)) {
            case 'W' -> wordIterator(locale);
            case 'L' -> lineIterator(locale);
            case 'V' -> withoutOtherDictionaries(wordIterator(locale));
            case 'M' -> withoutOtherDictionaries(lineIterator(locale));
            default -> throw new IllegalArgumentException(kind);
        };
    }

    static BreakIterator wordIterator(ULocale locale) {
        return BreakIterator.getWordInstance(locale);
    }

    static BreakIterator lineIterator(ULocale locale) {
        return BreakIterator.getLineInstance(locale);
    }

    static String boundaries(BreakIterator iterator, String text) {
        iterator.setText(text);
        List<Integer> offsets = new ArrayList<>();
        iterator.first();
        for (int offset; (offset = iterator.next()) != BreakIterator.DONE; ) offsets.add(offset);
        return indices(text, offsets);
    }

    /** Turns UTF-16 offsets, in ascending order, into indices of code points from 1. */
    static String indices(String text, List<Integer> offsets) {
        StringBuilder answer = new StringBuilder();
        int offset = 0;
        int index = 1;
        for (int next : offsets) {
            index += text.codePointCount(offset, next);
            offset = next;
            if (answer.length() > 0) answer.append(' ');
            answer.append(index);
        }
        return answer.toString();
    }

    static List<Integer> codePointOffsets(String text) {
        List<Integer> offsets = new ArrayList<>();
        for (int offset = 0; offset < text.length(); ) {
            offset += Character.charCount(text.codePointAt(offset));
            offsets.add(offset);
        }
        return offsets;
    }

    /** The rules of ICU4J, where only Thai, Lao and Khmer characters go to a dictionary. */
    static BreakIterator withoutOtherDictionaries(BreakIterator iterator) {
        String rules = iterator.toString();
        if (rules.contains("$ComplexContext")) {
            rules = replace(rules, "$dictionary=[$ComplexContext$dictionaryCJK];",
                    "$dictionary=[$ComplexContext&[[:Thai:][:Laoo:][:Khmr:]]];");
            rules = replace(rules, "$ALetterPlus=[$ALetter-$dictionaryCJK[$ComplexContext-$Extend-$Control]];",
                    "$ALetterPlus=[$ALetter[$ComplexContext-$Extend-$Control]];");
            rules = replace(rules, "$HangulSyllable$HangulSyllable{200};", "");
            rules = replace(rules, "$HangulSyllable{200};", "");
            rules = replace(rules, "$KanaKanji$KanaKanji{400};", "");
        } else {
            rules = replace(rules, "$dictionary=[$SA];", "$dictionary=[$SA&[[:Thai:][:Laoo:][:Khmr:]]];");
        }
        return new RuleBasedBreakIterator(rules);
    }

    static String replace(String rules, String old, String replacement) {
        require(rules.contains(old), "a rule of ICU4J 79.1: " + old);
        return rules.replace(old, replacement);
    }

    // The checks

    static void check() throws Exception {
        System.out.println("Java " + System.getProperty("java.version"));
        System.out.println("ICU4J " + VersionInfo.ICU_VERSION + ", Unicode " + UCharacter.getUnicodeVersion());
        require(VersionInfo.ICU_VERSION.equals(VersionInfo.getInstance(79, 1)), "ICU4J 79.1");
        require(UCharacter.getUnicodeVersion().equals(VersionInfo.getInstance(18, 0)), "Unicode 18.0");
        checkIndices();
        checkModels();
        for (String locale : LOCALES) checkLocale(new ULocale(locale));
    }

    /** Compares the indices with a known answer, and with the length of the text in UTF-32. */
    static void checkIndices() {
        String text = "a\uD83D\uDE00\u0E01\uD800\uDC00\uDBFF\uDFFFz";
        require(codePointOffsets(text).equals(List.of(1, 3, 4, 6, 8, 9)), "the UTF-16 offsets of a known text");
        require(indices(text, List.of(1, 3, 4, 6, 8, 9)).equals("2 3 4 5 6 7"), "the indices of a known text");
        require(indices(text, List.of(4, 9)).equals("4 7"), "the indices of some of its boundaries");
        Charset utf32 = Charset.forName("UTF-32BE");
        for (int offset : codePointOffsets(text)) {
            int index = text.substring(0, offset).getBytes(utf32).length / 4 + 1;
            require(indices(text, List.of(offset)).equals(Integer.toString(index)), "the index of offset " + offset);
        }
        System.out.println("Indices of code points: as expected, supplementary characters included");
    }

    /** ICU4J asks for a model before it takes a dictionary. The jar on Maven has none. */
    static void checkModels() {
        for (String name : new String[] {"Thai_graphclust_model4_heavy.res", "Burmese_graphclust_model5_heavy.res"}) {
            String path = "com/ibm/icu/impl/data/icudata/brkitr/" + name;
            require(Compare.class.getClassLoader().getResource(path) == null, "no model " + name);
        }
        System.out.println("Models (LSTM): none in the jar");
    }

    static void checkLocale(ULocale locale) throws Exception {
        BreakIterator words = wordIterator(locale);
        BreakIterator lines = lineIterator(locale);
        String sample = SAMPLES.get(locale.toString());
        require(!boundaries(words, sample).equals(boundaries(wordRulesOnly(words), sample)), "dictionary breaks in " + locale);
        boundaries(lines, sample);
        TreeSet<String> engines = new TreeSet<>();
        Field field = RuleBasedBreakIterator.class.getDeclaredField("gAllBreakEngines");
        field.setAccessible(true);
        for (Object engine : (Iterable<?>) field.get(null)) engines.add(engine.getClass().getSimpleName());
        String expected = ENGINES.get(locale.toString());
        require(engines.contains(expected), expected + " among " + engines);
        require(!engines.contains("LSTMBreakEngine"), "no model among " + engines);
        require(words.toString().equals(wordIterator(ULocale.ROOT).toString()), "the word rules of the root locale for " + locale);
        require(lines.toString().equals(lineIterator(ULocale.ROOT).toString()), "the line rules of the root locale for " + locale);
        System.out.println("Locale " + locale + ": rules of the root locale, " + expected);
    }

    /** Gives the dictionaries one private character, as ICU4J takes no empty set. */
    static BreakIterator wordRulesOnly(BreakIterator words) {
        return new RuleBasedBreakIterator(
                replace(words.toString(), "$dictionary=[$ComplexContext$dictionaryCJK];", "$dictionary=[\\uF8FF];"));
    }

    /** Compares the dictionaries in the jar with the text files, word by word. */
    static void checkDictionaries(Path directory) throws Exception {
        String[][] dictionaries = {
            {"Thai", "thaidict.txt", "E00"}, {"Laoo", "laodict.txt", "E80"}, {"Khmr", "khmerdict.txt", "1780"}
        };
        for (String[] each : dictionaries) {
            TreeSet<String> expected = new TreeSet<>();
            int count = 0;
            for (String line : Files.readAllLines(directory.resolve(each[1]))) {
                String word = line.replace("\uFEFF", "").trim();
                if (word.isEmpty() || word.startsWith("#")) continue;
                expected.add(word);
                count++;
            }
            require(count == expected.size(), "no word twice in " + each[1]);
            require(expected.equals(wordsInJar(each[0], Integer.parseInt(each[2], 16))), "the words of " + each[1] + " in the jar");
            System.out.println(each[1] + ": " + count + " words, the same as in the jar");
        }
    }

    static TreeSet<String> wordsInJar(String script, int start) throws Exception {
        Method load = Class.forName("com.ibm.icu.impl.breakiter.DictionaryData")
                .getDeclaredMethod("loadDictionaryFor", String.class);
        load.setAccessible(true);
        Object matcher = load.invoke(null, script);
        Field field = matcher.getClass().getDeclaredField("characters");
        field.setAccessible(true);
        TreeSet<String> words = new TreeSet<>();
        for (BytesTrie.Entry entry : new BytesTrie((byte[]) field.get(matcher), 0)) {
            StringBuilder word = new StringBuilder();
            for (int i = 0; i < entry.bytesLength(); i++) {
                int code = entry.byteAt(i) & 0xFF;
                word.append((char) (code == 0xFF ? 0x200D : code == 0xFE ? 0x200C : start + code));
            }
            words.add(word.toString());
        }
        return words;
    }

    static void require(boolean condition, String expectation) {
        if (!condition) throw new IllegalStateException("Expected " + expectation);
    }
}
