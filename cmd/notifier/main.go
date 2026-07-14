// Command notifier is the hello-world entrypoint for the jind-ai notifier
// plugin template. It echoes the JIN_* event environment to stderr so the
// author can confirm the plugin is wired up end-to-end before replacing this
// body with real notification logic.
package main

import (
	"fmt"
	"os"
	"sort"
	"strings"
)

func main() {
	var keys []string
	for _, kv := range os.Environ() {
		if strings.HasPrefix(kv, "JIN_") {
			keys = append(keys, kv)
		}
	}
	sort.Strings(keys)

	fmt.Fprintln(os.Stderr, "notifier: hello from jind-ai plugin template")
	for _, kv := range keys {
		fmt.Fprintln(os.Stderr, "  "+kv)
	}
}
