(ns demo-leiningen.core-test
  (:require [clojure.test :refer [deftest is testing]]
            [demo-leiningen.core :refer [greet]]))

(deftest greet-test
  (testing "default"
    (is (= "Hello, world!" (greet))))
  (testing "named"
    (is (= "Hello, leiningen!" (greet "leiningen")))))
