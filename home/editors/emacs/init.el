;;; init.el --- Ivan's Emacs config -*- lexical-binding: t; -*-

;;; Basics

(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file :no-error))

(setq use-short-answers t
      sentence-end-double-space nil
      ring-bell-function 'ignore)

(menu-bar-mode -1)
(tool-bar-mode -1)
(scroll-bar-mode -1)
(global-auto-revert-mode 1)
(recentf-mode 1)
(savehist-mode 1)
(show-paren-mode 1)
(setq show-paren-style 'mixed)
(which-key-mode 1)

(set-face-attribute 'default nil :family "JetBrainsMonoNL Nerd Font Mono" :height 110)
(set-face-attribute 'variable-pitch nil
                    :family "Atkinson Hyperlegible Next" :height 110)

(add-to-list 'custom-theme-load-path (expand-file-name "themes" user-emacs-directory))
(load-theme 'kurotake t)

;;; Completion

(use-package vertico
  :config
  (vertico-mode 1))

(use-package marginalia
  :config
  (marginalia-mode 1))

(use-package consult
  :bind (("C-x b" . consult-buffer)
         ("C-x C-r" . consult-recent-file)
         ("M-s r" . consult-ripgrep)
         ("M-s f" . consult-find)))

(use-package orderless
  :config
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

(use-package corfu
  :custom
  (corfu-auto t)
  (corfu-auto-delay 0.15)
  (corfu-auto-prefix 2)
  (corfu-cycle t)
  :config
  (global-corfu-mode 1)
  (require 'corfu-popupinfo)
  (corfu-popupinfo-mode 1))

(defun my/cape-setup ()
  "Add cape's dabbrev completion to this buffer."
  (require 'cape)
  (add-to-list 'completion-at-point-functions #'cape-dabbrev))

(use-package cape
  :hook ((prog-mode . my/cape-setup)
         (text-mode . my/cape-setup)))

;;; Projects and languages

(setq treesit-font-lock-level 4
      treesit-extra-load-path
      (list (expand-file-name "tree-sitter" user-emacs-directory)))

(use-package nix-ts-mode
  :mode "\\.nix\\'")

(use-package web-mode
  :mode "\\.vue\\'")

(use-package svelte-mode
  :mode "\\.svelte\\'")

(use-package envrc
  :config
  (envrc-global-mode 1)
  (define-key envrc-mode-map (kbd "C-c e") #'envrc-command-map))

(use-package eglot
  :config
  (setq eglot-sync-connect nil
        eglot-autoshutdown t
        eglot-events-buffer-size 0)
  (add-to-list 'eglot-server-programs '(nix-ts-mode "nixd")))

(defun my/eglot-maybe-start ()
  "Start eglot once envrc has put the devShell on `exec-path'."
  (when (memq major-mode
              '(elixir-ts-mode typescript-ts-mode tsx-ts-mode
                php-ts-mode java-ts-mode nix-ts-mode))
    (eglot-ensure)))

(add-hook 'envrc-mode-hook #'my/eglot-maybe-start)

(defvar-keymap my/eglot-map
  "r" #'eglot-rename
  "a" #'eglot-code-actions
  "f" #'eglot-format)

(global-set-key (kbd "C-c g") my/eglot-map)

(use-package apheleia
  :config
  (apheleia-global-mode 1))

(use-package diff-hl
  :config
  (require 'diff-hl-flydiff)
  (global-diff-hl-mode 1)
  (diff-hl-flydiff-mode 1))

;;; Agents

(use-package agent-shell
  :config
  (defvar-keymap my/agent-map
    "o" #'agent-shell-opencode-start-agent
    "r" #'agent-shell-send-region
    "w" #'agent-shell-new-worktree-shell
    "s" #'agent-shell-resume-session
    "p" #'agent-shell-prompt-compose)

  (global-set-key (kbd "C-c A") my/agent-map))

;;; Doom-style ui

(use-package doom-modeline
  :hook (after-init . doom-modeline-mode)
  :custom
  (doom-modeline-height 28)
  (doom-modeline-workspace-name t)
  (doom-modeline-persp-name t)
  :config
  (set-face-attribute 'doom-modeline-bar nil :background "#7db46c")
  (set-face-attribute 'doom-modeline-bar-inactive nil :background "#3a3a3a"))

(use-package dashboard
  :config
  (setq dashboard-startup-banner (expand-file-name "banner.txt" user-emacs-directory)
        dashboard-center-content t
        dashboard-vertically-center-content t
        dashboard-items '((recents . 7)
                          (bookmarks . 5)
                          (projects . 5)
                          (agenda . 7))
        dashboard-week-agenda t
        dashboard-projects-backend 'project-el
        dashboard-projects-switch-function #'my/persp-switch-project
        dashboard-set-file-icons t
        dashboard-set-heading-icons t
        dashboard-icon-type 'nerd-icons)
  (dashboard-setup-startup-hook))

(use-package hl-todo
  :config
  (global-hl-todo-mode 1))

(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

;;; Workspaces

(defun my/persp-add-agent-buffer (buf)
  "Add agent shell buffers to the current workspace."
  (with-current-buffer buf
    (derived-mode-p 'agent-shell-mode)))

(defun my/persp-new (name)
  "Create and switch to a new workspace named NAME."
  (interactive "sNew workspace: ")
  (persp-switch name))

(defun my/persp-switch-project (dir)
  "Switch to DIR's project workspace and open the project."
  (interactive (list (project-prompt-project-dir)))
  (let* ((project (project-current nil dir))
         (root (if project (project-root project) (expand-file-name dir)))
         (name (if project
                   (project-name project)
                 (file-name-nondirectory (directory-file-name root)))))
    (persp-switch name)
    (let ((default-directory root))
      (project-switch-project root))))

(defun my/persp-kill-current ()
  "Kill the current workspace."
  (interactive)
  (persp-kill (safe-persp-name (get-current-persp))))

(use-package persp-mode
  :custom
  (persp-save-dir (expand-file-name "persp/" user-emacs-directory))
  (persp-auto-save-opt 1)
  (persp-auto-resume-time 0)
  (persp-lighter nil)
  (persp-add-buffer-on-after-change-major-mode #'my/persp-add-agent-buffer)
  :config
  (persp-mode 1))

(defvar-keymap my/workspace-map
  "p" #'my/persp-switch-project
  "s" #'persp-switch
  "n" #'my/persp-new
  "r" #'persp-rename
  "k" #'my/persp-kill-current
  "a" #'persp-add-buffer
  "b" #'persp-switch-to-buffer
  "]" #'persp-next
  "[" #'persp-prev)

(global-set-key (kbd "C-c w") my/workspace-map)

;;; Org

(require 'project)

(defun my/org-project-todo-file ()
  "Visit a project's TODO.org and move point to its Tasks subtree."
  (let* ((dir (project-prompt-project-dir))
         (project (project-current nil dir))
         (root (if project (project-root project) (expand-file-name dir)))
         (file (expand-file-name "TODO.org" root)))
    (unless (file-exists-p file)
      (with-temp-file file
        (insert (format "#+title: TODO\n#+category: %s\n\n* Tasks\n"
                        (file-name-nondirectory (directory-file-name root))))))
    (find-file file)
    (goto-char (point-min))
    (if (re-search-forward "^\\*+ Tasks[ \t]*$" nil t)
        (progn
          (org-end-of-subtree)
          (unless (bolp) (newline)))
      (goto-char (point-max))
      (insert "\n* Tasks\n"))))

(defun my/sync-org-agenda-files ()
  "Include inbox.org and each repo's TODO.org in the agenda."
  (interactive)
  (setq org-agenda-files
        (delete-dups
         (append (list (expand-file-name "inbox.org" org-directory))
                 (file-expand-wildcards
                  (expand-file-name "~/Source/*/TODO.org"))))))

(use-package org
  :init
  (setq org-directory (expand-file-name "~/Source/notes")
        org-default-notes-file (expand-file-name "inbox.org" org-directory)
        org-startup-folded 'content
        org-log-done 'time
        org-return-follows-link t
        org-hide-emphasis-markers t
        org-ellipsis "…"
        org-todo-keywords
        '((sequence "TODO(t)" "NEXT(n)" "WAIT(w@/!)" "|" "DONE(d!)" "CANCELED(c@)")))
  :bind (("C-c a" . org-agenda)
         ("C-c c" . org-capture)
         ("C-c l" . org-store-link))
  :demand t
  :config
  (require 'org-agenda)
  (my/sync-org-agenda-files)
  (advice-add 'org-agenda :before #'my/sync-org-agenda-files)
  (add-hook 'dashboard-before-initialize-hook #'my/sync-org-agenda-files)
  (add-to-list 'org-agenda-custom-commands '("p" "Project tasks" alltodo ""))
  (setq org-capture-templates
        `(("t" "Todo" entry
           (file+headline ,(expand-file-name "inbox.org" org-directory) "Tasks")
           "* TODO %?\n%U\n")
          ("n" "Note" entry
           (file+headline ,(expand-file-name "inbox.org" org-directory) "Notes")
           "* %?\n%U\n")
          ("p" "Project task" entry
           (function my/org-project-todo-file)
           "* TODO %?\n%U\n")
          ("d" "Denote note" plain
           (file denote-last-path)
           #'denote-org-capture
           :no-save t
           :immediate-finish nil
           :kill-buffer t
           :jump-to-captured t))))

(use-package org-modern
  :after org
  :config
  (global-org-modern-mode 1))

;;; Denote

(use-package denote
  :init
  (setq denote-directory (expand-file-name "notes/" org-directory))
  :bind (("C-c n n" . denote-open-or-create)
         ("C-c n l" . denote-link)
         ("C-c n b" . denote-backlinks))
  :demand t
  :config
  (denote-rename-buffer-mode 1))

(use-package denote-journal
  :after denote
  :bind ("C-c n j" . denote-journal-new-or-existing-entry))

(use-package consult-denote
  :bind (("C-c n f" . consult-denote-find)
         ("C-c n g" . consult-denote-grep)))

;;; Git

(require 'magit)
(global-set-key (kbd "C-x g") #'magit-status)
