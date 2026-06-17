(defproject demo-leiningen "0.1.0"
  :description "Example package wired for the Leiningen local-dev + CI setup"
  :url "https://github.com/OWNER/REPO"
  :license {:name "MIT"}
  :dependencies [[org.clojure/clojure "1.12.0"]]
  :plugins [[lein-cljfmt "0.9.2"]]
  ;; Publishing: GitHub Packages by default (CI uses the ephemeral GITHUB_TOKEN read from
  ;; the GITHUB_ACTOR / GITHUB_TOKEN env vars). Replace OWNER/REPO; use Clojars for OSS.
  :deploy-repositories [["github" {:url "https://maven.pkg.github.com/OWNER/REPO"
                                   :username :env/github_actor
                                   :password :env/github_token
                                   :sign-releases false}]])
