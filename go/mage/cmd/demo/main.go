// Command demo prints a greeting — gives `build` a real binary to produce.
package main

import (
	"fmt"
	"os"

	demo "example.com/demo"
)

func main() {
	name := ""
	if len(os.Args) > 1 {
		name = os.Args[1]
	}
	fmt.Println(demo.Greet(name))
}
