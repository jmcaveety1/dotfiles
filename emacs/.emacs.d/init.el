; Defaults
(setq inhibit-startup-message 1)

(scroll-bar-mode -1)
(tool-bar-mode -1)
(tooltip-mode -1)
(set-fringe-mode 10)
(menu-bar-mode -1)

(setq visible-bell t)
(electric-pair-mode 1)

;; Set up font
(set-face-attribute 'default nil :font "CaskaydiaCove NF" :height 200)


;; Make ESC quit prompts

(global-set-key (kbd "<escape>") 'keyboard-escape-quit)

;; Initialize package sources

(require 'package)

(setq package-archives '(("melpa" . "https://melpa.org/packages/")
                         ("org" . "https://orgmode.org/elpa/")
                         ("elpa" . "https://elpa.gnu.org/packages/")
			 ("gnu-devel" . "https://elpa.gnu.org/devel/")))

(package-initialize)

(package-refresh-contents)


;; Set up line numbers
(column-number-mode)
(global-display-line-numbers-mode t)

(dolist (mode '(org-mode-hook
		 term-mode-hook
		 eshell-mode-hook
		 treemacs-mode-hook))
  (add-hook mode (lambda () (display-line-numbers-mode 0 ))))

;; Initialize use-package on non-Linux platforms

(unless (package-installed-p 'use-package)
   (package-install 'use-package))

(require 'use-package)

(setq use-package-always-ensure t)
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("f9d423fcd4581f368b08c720f04d206ee80b37bfb314fa37e279f554b6f415e9"
     default))
 '(ispell-dictionary nil)
 '(package-selected-packages
   '(all-the-icons cmake-mode command-log-mode company counsel
		   counsel-projectile doom-modeline doom-themes evil
		   evil-collection evil-magit exec-path-from-shell
		   flycheck forge general gnu-elpa-keyring-update
		   go-mode helpful hl-todo hydra ivy ivy-rich lsp-ivy
		   lsp-mode lsp-treemacs lsp-ui magit projectile
		   rainbow-delimiters typescript-mode use-package
		   which-key yaml-mode))
 '(rustic-ansi-faces
   (vector (catppuccin-color 'surface1) (catppuccin-color 'red)
	   (catppuccin-color 'green) (catppuccin-color 'yellow)
	   (catppuccin-color 'blue) (catppuccin-color 'pink)
	   (catppuccin-color 'teal) (catppuccin-color 'subtext1))))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 )

(use-package command-log-mode)
(use-package catppuccin-theme)

(setq catppuccin-flavor 'mocha)
(load-theme 'catppuccin t)

;; Use system path
(use-package exec-path-from-shell)

;; Set up Ivy for completions
(use-package ivy
  :diminish
  :bind (("C-s" . swiper)
         :map ivy-minibuffer-map
         ("TAB" . ivy-alt-done)
         ("C-l" . ivy-alt-done)
         ("C-j" . ivy-next-line)
         ("C-k" . ivy-previous-line)
         :map ivy-switch-buffer-map
         ("C-k" . ivy-previous-line)
         ("C-l" . ivy-done)
         ("C-d" . ivy-switch-buffer-kill)
         :map ivy-reverse-i-search-map
         ("C-k" . ivy-previous-line)
         ("C-d" . ivy-reverse-i-search-kill))
  :config

  (ivy-mode 1))

;; Set up Counsel
(use-package counsel
  :bind (("M-x" . counsel-M-x)
	 ("C-x b" . counsel-ibuffer)
	 ("C-x C-f" . counsel-find-file)
	 :map minibuffer-local-map
	 ("C-r" . 'counsel-minibuffer-history))
  :config
  (setq ivy-initial-inputs-alist nil))

(use-package all-the-icons)

(use-package doom-modeline
  :ensure t
  :init (doom-modeline-mode 1))

(use-package doom-themes)

;; Rainbow delimiters
(use-package rainbow-delimiters
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package which-key
  :init (which-key-mode)
  :diminish which-key-mode
  :config
  (setq which-key-idle-delay 0.3))

(use-package ivy-rich
  :init
  (ivy-rich-mode 1))


(use-package helpful
  :commands (helpful-callable helpful-variable helpful-command helpful-key)
  :custom
  (counsel-describe-function-function #'helpful-callable)
  (counsel-describe-variable-function #'helpful-variable)
  :bind
  ([remap describe-function] . counsel-describe-function)
  ([remap describe-command] . helpful-command)
  ([remap describe-variable] . counsel-describe-variable)
  ([remap describe-key] . helpful-key))

(use-package general
  :config
  (general-create-definer jm/leader-keys
    :keymaps '(normal insert visual emacs)
    :prefix "SPC"
    :global-prefix "C-SPC")

  (jm/leader-keys
   "t" '(:ignore t :which-key "toggles")
   "tt" '(counsel-load-theme :which-key "choose theme")))

(general-define-key
 "C-M-j" 'counsel-switch-buffer)

(defun jm/evil-hook ()
  (dolist (mode '(custom-mode
		  git-rebase-mode
		  term-mode
		  eshell-mode
		  ))
    (add-to-list 'evil-emacs-state-modes mode)))

(use-package evil
  :init
  (setq evil-want-integration t)
  (setq evil-want-keybinding nil)
  (setq evil-want-C-u-scroll t)
  (setq evil-want-C-i-jump nil)
  (evil-mode 1)
  :hook (evil-mode . jm/evil-hook)
  :config
  (define-key evil-insert-state-map (kbd "C-g") 'evil-normal-state)
  ;(define-key evil-insert-state-map (kbd "C-h") 'evil-delete-backward-char-and-join)

  ;; Use visual line motions even outside of visual-line-mode buffers
  (evil-global-set-key 'motion "j" 'evil-next-visual-line)
  (evil-global-set-key 'motion "k" 'evil-previous-visual-line)

  (evil-set-initial-state 'messages-buffer-mode 'normal)
  (evil-set-initial-state 'dashboard-mode 'normal))

(use-package evil-collection
  :after evil
  :config
  (evil-collection-init))

(use-package hydra)

(defhydra hydra-text-scale (:timeout 4)
  "scale text"
  ("j" text-scale-increase "in")
  ("k" text-scale-decrease "out")
  ("f" nil "finished" :exit t))

(jm/leader-keys
  "t s" '(hydra-text-scale/body :which-key "scale text")
  "f g" 'counsel-projectile-rg
  "n" '(treemacs :which-key "Treemacs")
  "d" '(treemacs-select-directory :which-key "Treemacs Select Dir"))

(use-package projectile
  :diminish projectile-mode
  :custom ((projectile-completion-system 'ivy))
  :config (projectile-mode)
  :bind-keymap
  ("C-c p" . projectile-command-map)
  :init
  (when (file-directory-p "$HOME/dev")
    (setq projectile-project-search-path '("$HOME/dev")))
  (setq projectile-switch-project-action #'projectile-dired))

(use-package counsel-projectile
  :config (counsel-projectile-mode))

(use-package magit
  :commands (magit-status magit-get-current-branch)
  :custom
  (magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1))
(use-package forge)

(let ((go-bin (expand-file-name "/usr/local/go/bin")))
  (setenv "PATH" (concat go-bin ":" (getenv "PATH")))
  (add-to-list 'exec-path go-bin))

(use-package lsp-mode
  :commands (lsp lsp-deferred)
  :bind
  ("M-RET" . lsp-execute-code-action)
  :init
  (setq lsp-keymap-prefix "C-c l")
  :config
  (lsp-enable-which-key-integration t)
  (setq lsp-go-analyses '((shadow . t)
			  (simplifycompositlit . :json-false))))

(use-package typescript-mode
  :mode "\\.ts\\'"
  :hook (typescript-mode . lsp-deferred)
  :config
  (setq typescript-indent-level 2))

(use-package go-mode
  :mode "\\.go'"
  :hook (go-mode . (lambda ()
		     ;; configure indents
		     (setq-local indent-tabs-mode nil)
		     (setq-local tab-width 2)
		     (setq-local standard-indent 2)

					;(local-set-key (kbd "TAB") 'indent-for-tab-command)
		     (lsp)
		     (add-hook 'before-save-hook
			       ( lambda()
				 (when (fboundp 'lsp-format-buffer)
				   (let ((ident-tabs-mode nil))
				     (lsp-format-buffer))))
			       nil t)
		     (setq-local lsp-go-gopls-env
				 '(("GOPLS_FORMATTING_USE_TABS" . "false")
				   ("GOPLS_FORMATTING_TAB_WIDTH" . "2"))))))
  
(use-package yaml-mode
  :mode "\\.yaml'"
  :hook (yaml-mode . lsp-deferred))

(use-package lsp-ui
  :after lsp-mode
  :config
  (setq lsp-ui-sideline-enable t)
  (setq lsp-ui-sideline-show-diagnostics t)
  (setq lsp-ui-sideline-show-code-actions t)
  (setq lsp-ui-sideline-delay 0.2)
  (setq lsp-ui-sideline-update-mode 'point)
  (setq lsp-ui-sideline-ignore-duplicate t)
  (setq lsp-ui-sideline-show-hover nil)
  (setq lsp-ui-doc-enable t)
  )

(add-hook 'lsp-mode-hook 'lsp-ui-mode)

(use-package flycheck
  :init (global-flycheck-mode)
  :hook (lsp-mode . flycheck-mode))

;; Set up company mode
(use-package company
  :after lsp-mode
  :hook (lsp-mode . company-mode)
  ;:bind (:map company-active-map
;	      ("<tab>" . company-complete-selection))
 ; (:map lsp-mode-map
;	("<tab>" . company-indent-or-complete-common))
  :custom
  (company-minimum-prefix-length 1)
  (company-idle-delay 0.0))

(add-hook 'lsp-mode-hook 'flycheck-mode)

(use-package lsp-treemacs
  :after lsp)

; TODO: set up key binds for this to search symbols easier
(use-package lsp-ivy)

(use-package hl-todo
  :hook ((org-mode . hl-todo-mode)
         (prog-mode . hl-todo-mode))
  :config
  (setq hl-todo-highlight-punctuation ":"
        hl-todo-keyword-faces
        `(("TODO"       warning bold)
          ("FIXME"      error bold)
          ("HACK"       font-lock-constant-face bold)
          ("REVIEW"     font-lock-keyword-face bold)
          ("NOTE"       success bold)
          ("DEPRECATED" font-lock-doc-face bold))))
