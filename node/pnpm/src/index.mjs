// Tiny example package for the pnpm setup.
export const version = "0.1.0";

/** Return a friendly greeting. */
export function greet(name = "world") {
  return `Hello, ${name}!`;
}
