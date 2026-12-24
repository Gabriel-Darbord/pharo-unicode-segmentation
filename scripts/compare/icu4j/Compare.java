import com.ibm.icu.lang.UCharacter;
import com.ibm.icu.lang.UProperty;
import com.ibm.icu.lang.UScript;
import com.ibm.icu.text.BreakIterator;
import com.ibm.icu.text.RuleBasedBreakIterator;
import com.ibm.icu.util.BytesTrie;
import com.ibm.icu.util.CharsTrie;
import com.ibm.icu.util.ULocale;
import com.ibm.icu.util.VersionInfo;
import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStreamReader;
import java.io.PrintStream;
import java.lang.reflect.Field;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.nio.charset.Charset;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.text.CharacterIterator;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.TreeSet;

/**
 * Finds word and line boundaries with ICU4J, for UnicodeDictionaryComparison.
 * See docs/dictionaries.md.
 *
 * <pre>
 *   java -cp icu4j-79.1.jar Compare.java --check
 *   java -cp icu4j-79.1.jar Compare.java --dictionaries data/icu-79.1
 *   java -cp icu4j-79.1.jar Compare.java &lt; strings.txt &gt; answers.txt
 *   java -cp icu4j-79.1.jar Compare.java --as-found &lt; strings.txt &gt; answers.txt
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
 *
 * ICU4J makes an engine when a text first needs it, and asks the engine for
 * characters without a dictionary before all others. So its answer about a text
 * depends on the texts before it. orderEngines makes every engine first, and
 * puts that one last, where ICU4C has it. --as-found leaves them alone.
 *
 * At the end, the standard error says which engine has cut how many runs.
 */
public class Compare {

    static final String[] LOCALES = {"th", "lo", "km", "my", "zh", "ja"};
    static final Map<String, String> ENGINES = Map.of(
            "th", "ThaiBreakEngine", "lo", "LaoBreakEngine", "km", "KhmerBreakEngine",
            "my", "BurmeseBreakEngine", "zh", "CjkBreakEngine", "ja", "CjkBreakEngine");
    static final Map<String, String> SAMPLES = Map.of(
            "th", "ภาษาไทยง่าย", "lo", "ພາສາລາວງ່າຍ", "km", "ភាសាខ្មែរងាយ",
            "my", "မြန်မာစာ", "zh", "中文很容易", "ja", "日本語は簡単です");

    /** The runs that each engine has cut, and the UTF-16 units in them. */
    static final Map<String, long[]> USED = new TreeMap<>();

    /** True while the locale of the question asks for phrases, as ja@lw=phrase does. */
    static boolean phrases;

    public static void main(String[] arguments) throws Exception {
        if (arguments.length == 1 && arguments[0].equals("--check")) check();
        else if (arguments.length == 2 && arguments[0].equals("--dictionaries")) checkDictionaries(Path.of(arguments[1]));
        else if (arguments.length == 0) {
            orderEngines();
            answer();
            reportEngines();
        } else if (arguments.length == 1 && arguments[0].equals("--as-found")) answer();
        else throw new IllegalArgumentException("See the comment of this class.");
    }

    static void answer() throws IOException {
        Map<String, BreakIterator> iterators = new HashMap<>();
        BufferedReader in = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.US_ASCII));
        try (PrintStream out = new PrintStream(System.out, false, StandardCharsets.US_ASCII)) {
            for (String line; (line = in.readLine()) != null; ) {
                String[] fields = line.trim().split(" ");
                phrases = asksForPhrases(fields[0]);
                StringBuilder text = new StringBuilder();
                for (int i = 1; i < fields.length; i++) text.appendCodePoint(Integer.parseInt(fields[i], 16));
                out.print(fields[0].equals("U")
                        ? indices(text.toString(), codePointOffsets(text.toString()))
                        : boundaries(iterators.computeIfAbsent(fields[0], Compare::iteratorFor), text.toString()));
                out.print('\n');
            }
        }
    }

    static ULocale localeOf(String kind) {
        return kind.length() == 1 ? ULocale.ROOT : new ULocale(kind.substring(2));
    }

    static boolean asksForPhrases(String kind) {
        return "phrase".equals(localeOf(kind).getKeywordValue("lw"));
    }

    static BreakIterator iteratorFor(String kind) {
        ULocale locale = localeOf(kind);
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

    // The engines

    @SuppressWarnings("unchecked")
    static Collection<Object> engines() throws ReflectiveOperationException {
        Field field = RuleBasedBreakIterator.class.getDeclaredField("gAllBreakEngines");
        field.setAccessible(true);
        return (Collection<Object>) field.get(null);
    }

    /**
     * Makes every engine, with the characters that have none, and counts what
     * they do. An engine that uses a model stops the program.
     */
    static void orderEngines() throws ReflectiveOperationException {
        BreakIterator words = wordIterator(ULocale.ROOT);
        for (String sample : SAMPLES.values()) boundaries(words, sample);
        boundaries(words, "한국어");
        for (int c = 0; c <= 0x10FFFF; c++) {
            if (UCharacter.getIntPropertyValue(c, UProperty.LINE_BREAK) == UCharacter.LineBreak.COMPLEX_CONTEXT
                    || UCharacter.getIntPropertyValue(c, UProperty.WORD_BREAK) == UCharacter.WordBreak.KATAKANA)
                boundaries(words, Character.toString(c));
        }
        Collection<Object> engines = engines();
        Object unhandled = engines.iterator().next();
        require(engineName(unhandled).equals("UnhandledBreakEngine"), "the engine without a dictionary first");
        engines.remove(unhandled);
        List<Object> ordered = new ArrayList<>(engines);
        ordered.add(unhandled);
        engines.clear();
        for (Object engine : ordered) engines.add(counting(engine));
        require(engines.size() == 7, "seven engines, not " + engines.size());
    }

    static String engineName(Object engine) {
        return engine.getClass().getSimpleName();
    }

    static Object counting(Object engine) throws ReflectiveOperationException {
        Class<?> type = Class.forName("com.ibm.icu.impl.breakiter.LanguageBreakEngine");
        String name = engineName(engine)
                + (engineName(engine).equals("CjkBreakEngine") && handles(engine, 0xAC00) ? " (Korean)" : "");
        require(!name.startsWith("LSTM") && !name.startsWith("Ml"), "no engine with a model");
        return Proxy.newProxyInstance(type.getClassLoader(), new Class<?>[] {type}, (proxy, method, arguments) -> {
            if (method.getName().equals("findBreaks")) {
                boolean cutsPhrases = (Boolean) arguments[4];
                require(!cutsPhrases || phrases, "phrases only where the locale asks for them");
                CharacterIterator text = (CharacterIterator) arguments[0];
                int start = text.getIndex();
                Object answer = call(engine, method, arguments);
                long[] counts = USED.computeIfAbsent(cutsPhrases ? name + ", phrases" : name, key -> new long[2]);
                counts[0]++;
                counts[1] += text.getIndex() - start;
                return answer;
            }
            return call(engine, method, arguments);
        });
    }

    static boolean handles(Object engine, int c) throws ReflectiveOperationException {
        return (Boolean) engine.getClass().getMethod("handles", int.class).invoke(engine, c);
    }

    static Object call(Object receiver, Method method, Object[] arguments) throws Throwable {
        try {
            return method.invoke(receiver, arguments);
        } catch (InvocationTargetException e) {
            throw e.getCause();
        }
    }

    static void reportEngines() {
        USED.forEach((name, counts) ->
                System.err.println(name + ": " + counts[0] + " runs, " + counts[1] + " UTF-16 units"));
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
        checkEngines();
    }

    /** Which engine takes the text of which language, and that their order changes nothing in a new process. */
    static void checkEngines() throws Exception {
        BreakIterator words = wordIterator(ULocale.ROOT);
        String text = "\u3031ー漢字";
        String before = boundaries(words, text);
        orderEngines();
        require(before.equals(boundaries(words, text)), "the answer of a new process");
        for (Map.Entry<String, String> sample : SAMPLES.entrySet()) {
            USED.clear();
            boundaries(words, sample.getValue());
            require(USED.keySet().equals(new TreeSet<>(List.of(ENGINES.get(sample.getKey())))),
                    "one engine for " + sample.getKey() + ", not " + USED.keySet());
        }
        System.out.println("Engines: one for each script, in the order of ICU4C");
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
        String setting = "com.ibm.icu.impl.breakiter.useMLPhraseBreaking";
        require(!Boolean.parseBoolean(com.ibm.icu.impl.ICUConfig.get(setting, "false")), "no model for Japanese phrases");
        System.out.println("Model for Japanese phrases: off");
    }

    static void checkLocale(ULocale locale) throws Exception {
        BreakIterator words = wordIterator(locale);
        BreakIterator lines = lineIterator(locale);
        String sample = SAMPLES.get(locale.toString());
        require(!boundaries(words, sample).equals(boundaries(wordRulesOnly(words), sample)), "dictionary breaks in " + locale);
        boundaries(lines, sample);
        TreeSet<String> engines = new TreeSet<>();
        for (Object engine : engines()) engines.add(engineName(engine));
        String expected = ENGINES.get(locale.toString());
        require(engines.contains(expected), expected + " among " + engines);
        require(!engines.contains("LSTMBreakEngine"), "no model among " + engines);
        require(words.toString().equals(wordIterator(ULocale.ROOT).toString()), "the word rules of the root locale for " + locale);
        // Chinese and Japanese have line rules of their own, which allow more breaks beside small kana and some signs.
        boolean sameLines = lines.toString().equals(lineIterator(ULocale.ROOT).toString());
        require(sameLines == !expected.equals("CjkBreakEngine"), "the line rules known for " + locale);
        System.out.println("Locale " + locale + ": rules of the root locale" + (sameLines ? "" : " for words") + ", " + expected);
    }

    /** Gives the dictionaries one private character, as ICU4J takes no empty set. */
    static BreakIterator wordRulesOnly(BreakIterator words) {
        return new RuleBasedBreakIterator(
                replace(words.toString(), "$dictionary=[$ComplexContext$dictionaryCJK];", "$dictionary=[\\uF8FF];"));
    }

    /** Compares the dictionaries in the jar with the text files, word by word. */
    static void checkDictionaries(Path directory) throws Exception {
        String[][] dictionaries = {
            {"Thai", "thaidict.txt", "E00"}, {"Laoo", "laodict.txt", "E80"}, {"Khmr", "khmerdict.txt", "1780"},
            {"Mymr", "burmesedict.txt", "1000"}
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
        TreeMap<String, Integer> costs = new TreeMap<>();
        for (String line : Files.readAllLines(directory.resolve("cjdict.txt"))) {
            String entry = line.replace("\uFEFF", "").trim();
            if (entry.isEmpty() || entry.startsWith("#")) continue;
            String[] fields = entry.split("\t");
            require(costs.put(fields[0], Integer.valueOf(fields[1])) == null, "no word twice in cjdict.txt: " + fields[0]);
        }
        require(costs.equals(costsInJar()), "the words of cjdict.txt and their costs in the jar");
        System.out.println("cjdict.txt: " + costs.size() + " words, with the same costs as in the jar");
    }

    static Object dictionaryInJar(String script) throws Exception {
        Method load = Class.forName("com.ibm.icu.impl.breakiter.DictionaryData")
                .getDeclaredMethod("loadDictionaryFor", String.class);
        load.setAccessible(true);
        Object matcher = load.invoke(null, script);
        Field field = matcher.getClass().getDeclaredField("characters");
        field.setAccessible(true);
        return field.get(matcher);
    }

    static TreeMap<String, Integer> costsInJar() throws Exception {
        TreeMap<String, Integer> costs = new TreeMap<>();
        for (CharsTrie.Entry entry : new CharsTrie((CharSequence) dictionaryInJar("Hira"), 0))
            costs.put(entry.chars.toString(), entry.value);
        return costs;
    }

    static TreeSet<String> wordsInJar(String script, int start) throws Exception {
        TreeSet<String> words = new TreeSet<>();
        for (BytesTrie.Entry entry : new BytesTrie((byte[]) dictionaryInJar(script), 0)) {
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
