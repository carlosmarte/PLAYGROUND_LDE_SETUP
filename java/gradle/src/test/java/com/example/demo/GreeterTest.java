package com.example.demo;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class GreeterTest {
  @Test
  void greetDefault() {
    assertEquals("Hello, world!", Greeter.greet());
  }

  @Test
  void greetNamed() {
    assertEquals("Hello, gradle!", Greeter.greet("gradle"));
  }
}
