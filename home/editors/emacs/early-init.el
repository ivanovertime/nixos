;;; early-init.el --- Startup tunables -*- lexical-binding: t; -*-

(setq package-enable-at-startup nil
      inhibit-startup-screen t
      gc-cons-threshold (* 64 1024 1024)
      read-process-output-max (* 1024 1024)
      native-comp-async-report-warnings-errors 'silent)

(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 16 1024 1024))))
