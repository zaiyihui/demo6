package main

import (
	"fmt"
	"golang.org/x/crypto/bcrypt"
)

func main() {
	// Test1234 的哈希
	hash1, _ := bcrypt.GenerateFromPassword([]byte("Test1234"), 10)
	fmt.Println("Test1234:", string(hash1))

	// Demo1234 的哈希
	hash2, _ := bcrypt.GenerateFromPassword([]byte("Demo1234"), 10)
	fmt.Println("Demo1234:", string(hash2))
}
