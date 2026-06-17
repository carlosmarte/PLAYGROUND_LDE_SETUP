package com.example.demo

class GreeterSuite extends munit.FunSuite {
  test("greet default") {
    assertEquals(Greeter.greet(), "Hello, world!")
  }

  test("greet named") {
    assertEquals(Greeter.greet("sbt"), "Hello, sbt!")
  }
}
