import js from "@eslint/js";

export default [
  js.configs.recommended,
  {
    files: ["src/**/*.mjs", "test/**/*.mjs"],
    languageOptions: { ecmaVersion: 2023, sourceType: "module" },
  },
];
