// Command compare reads the strings that UnicodeImplementationComparison wrote,
// and prints the boundaries that github.com/rivo/uniseg finds in each of them.
// See docs/testing.md.
package main

import (
	"bufio"
	"fmt"
	"os"
	"strconv"
	"strings"
	"unicode/utf8"

	"github.com/rivo/uniseg"
)

func main() {
	in := bufio.NewScanner(os.Stdin)
	out := bufio.NewWriter(os.Stdout)
	defer out.Flush()
	for in.Scan() {
		fields := strings.Fields(in.Text())
		var text strings.Builder
		for _, field := range fields[1:] {
			codePoint, err := strconv.ParseInt(field, 16, 32)
			if err != nil {
				panic(err)
			}
			text.WriteRune(rune(codePoint))
		}
		fmt.Fprintln(out, strings.Join(boundaries(fields[0], text.String()), " "))
	}
	if err := in.Err(); err != nil {
		panic(err)
	}
}

func boundaries(kind, text string) (found []string) {
	index, state := 1, -1
	for len(text) > 0 {
		var segment, mark string
		switch kind {
		case "G":
			segment, text, _, state = uniseg.FirstGraphemeClusterInString(text, state)
		case "W":
			segment, text, state = uniseg.FirstWordInString(text, state)
		case "S":
			segment, text, state = uniseg.FirstSentenceInString(text, state)
		case "L":
			var must bool
			segment, text, must, state = uniseg.FirstLineSegmentInString(text, state)
			if must {
				mark = "!"
			}
		default:
			panic("unknown kind " + kind)
		}
		index += utf8.RuneCountInString(segment)
		found = append(found, strconv.Itoa(index)+mark)
	}
	return found
}
