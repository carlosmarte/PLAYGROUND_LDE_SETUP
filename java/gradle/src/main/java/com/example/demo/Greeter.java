package com.example.demo;

/** Tiny example library for the Gradle setup. */
public final class Greeter {
  private Greeter() {}

  /** Return a friendly greeting for {@code name}. */
  public static String greet(String name) {
    return "Hello, " + name + "!";
  }

  /** Return a friendly greeting for the world. */
  public static String greet() {
    return greet("world");
  }
}
