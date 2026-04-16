package main

import (
	"log"
	"net/http"
)

func main() {
	http.HandleFunc("/", func(w http.ResponseWriter, r *http.Request) {
		_, _ = w.Write([]byte("ok"))
	})

	log.Println("listening on :8080 hot reload check v2")
	log.Fatal(http.ListenAndServe(":8080", nil))
}
