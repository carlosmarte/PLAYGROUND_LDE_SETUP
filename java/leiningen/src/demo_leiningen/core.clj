(ns demo-leiningen.core)

(defn greet
  "Return a friendly greeting."
  ([] (greet "world"))
  ([name] (str "Hello, " name "!")))

(defn -main
  "Print a greeting for the first arg (or the world)."
  [& args]
  (println (apply greet args)))
