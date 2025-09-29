;; -----------------------------------------
;; macOS modifier keys: Use Command as Meta, keep Option for special characters
(setq mac-command-modifier 'meta)
(setq mac-option-modifier nil)
(setq mac-right-option-modifier nil)
;;(add-to-list 'load-path "~/.emacs.d/vendor/gist.el")
;; (require 'gist)


;; ----------------------------------------
;; Setting up packages

(require 'package)
(setq package-archives '(("gnu" . "https://elpa.gnu.org/packages/")
                         ("nongnu" . "https://elpa.nongnu.org/nongnu/")
                         ("melpa" . "https://melpa.org/packages/")))



(package-initialize)

(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))



;; ----------------------------------------
; (load-theme 'dracula t)

;; -- TODO
;; yasnippets

(use-package yasnippet
  :ensure t
  :init
  (yas-global-mode 1)
  :config
  (setq yas-snippet-dirs
        '("~/.emacs.d/snippets"         ;; personal snippets
          yas-installed-snippets-dir)) ;; package-provided snippets
  :bind
  (:map yas-minor-mode-map
        ("C-c y n" . yas-new-snippet)
        ("C-c y i" . yas-insert-snippet)
        ("C-c y v" . yas-visit-snippet-file)
        ("C-c y l" . yas-describe-tables)
        ("C-c y g" . yas-reload-all)))


;; Create an org-mode snippet with the provided lines
(defun my-org-setup-snippet ()
  (let* ((snippets-dir "~/.emacs.d/snippets/org-mode")
         (snippet-file (expand-file-name "my-org-header-snippet" snippets-dir)))
    (unless (file-exists-p snippets-dir)
      (make-directory snippets-dir))
    (unless (file-exists-p snippet-file)
      (with-temp-buffer
        (insert "# -*- mode: snippet -*-\n")
        (insert "# name: My org header\n")
        (insert "# key: orgheader\n")
        (insert "# --\n")
        (insert "#+HTML_HEAD: <link rel=\"stylesheet\" type=\"text/css\" href=\"https://gongzhitaao.org/orgcss/org.css\"/>\n")
        (insert "#+OPTIONS: toc:nil\n")
        (write-file snippet-file)))))

(my-org-setup-snippet)


;; Helm
;; Install and configure Helm
(use-package helm
  :ensure t
  :init
  (helm-mode 1)
  :bind (("M-x" . helm-M-x)
         ("C-x C-f" . helm-find-files)
         ("C-x b" . helm-buffers-list)
         ("C-x r b" . helm-filtered-bookmarks)
         ("C-c h o" . helm-occur))
  :config
  (setq helm-split-window-inside-p t
        helm-move-to-line-cycle-in-source t
        helm-ff-search-library-in-sexp t
        helm-scroll-amount 8
        helm-ff-file-name-history-use-recentf t
        helm-echo-input-in-header-line t))

;; Helm Org mode support
(use-package helm-org
  :ensure t
  :after org
  :commands (helm-org-headlines helm-org-parent-headlines)
  :bind (:map org-mode-map
              ("C-c h h" . helm-org-headlines)
              ("C-c h p" . helm-org-parent-headlines)))











;; ----------------------------------------
;;;--------------------------------------------------------------------------------
;;;--------------------------------------------------------------------------------
;;;--------------------------------------------------------------------------------




;; Gist
(use-package gist
  :ensure t
  :commands (gist-region gist-region-private gist-buffer gist-buffer-private)
  :bind (("C-c g r" . gist-region)
         ("C-c g R" . gist-region-private)
         ("C-c g b" . gist-buffer)
         ("C-c g B" . gist-buffer-private)))


(defun gist-region-fname ()
  "Create a public gist from the selected region with a specified filename. This function was created by ChatGPT 4.0."
  (interactive)
  (unless (require 'gist nil t)
    (error "You need to install the gist package to use this function"))
  (let* ((filename (read-string "Enter filename for the gist: "))
         (content (buffer-substring-no-properties (region-beginning) (region-end)))
         (extension (file-name-extension filename))
         (temp-file (make-temp-file (file-name-base filename) nil (concat "." extension) content)))
    (unwind-protect
        (gist-files (list temp-file) t)
      (delete-file temp-file))))
(global-set-key (kbd "C-c g f") 'gist-region-fname)

;; git config --global github.oauth-token [REMOVED FOR SECURITY]

;; org-mode
(require 'ox-html)

(org-export-define-derived-backend 'my-html 'html
  :translate-alist '((special-block . my-org-ignore-ai-block)))

(defun my-org-ignore-ai-block (special-block contents info)
  "Ignore contents of AI block during export."
  (when (not (string= (downcase (org-element-property :type special-block)) "ai"))
    contents))

;; (add-to-list 'org-export-registered-backends '(my-html "My HTML" org-html-export-to-html))
(add-to-list 'org-export-backends 'my-html)


(defun sjb/select-org-src-block ()
  "Set the mark and the point around the contents of the current org-src block."
  (interactive)
  (unless (org-in-src-block-p)
    (error "Not in a source block"))
  (let ((element (org-element-context)))
    (when (eq (org-element-type element) 'src-block)
      (goto-char (org-element-property :begin element))
      (forward-line)
      (set-mark (point))
      (goto-char (org-element-property :end element))
      (forward-line -2)
      (end-of-line))))

(define-key org-mode-map (kbd "C-c s") #'sjb/select-org-src-block)


(use-package htmlize
  :ensure t
  :config
  (setq org-html-htmlize-output-type 'css))


(setq backup-directory-alist '(("." . "~/MyEmacsBackups")))


;; magit
(use-package magit
  :ensure t
  :bind (("C-c j" . magit-status)
         ("C-x M-g" . magit-dispatch-popup))
  :config
  (setq magit-diff-options '("--histogram"))
  (setq magit-log-margin-show-committer-date t)
  (setq magit-log-margin-spec '((?a . 1)
                                 (?c . magit-log-margin-width)
                                 (?r . 1)
                                 (?X . 1)
                                 (?H . 1)
                                 (?s . 50) ; shorter summary
                                 (?d . 0)))
  (setq magit-commit-show-diff nil)
  (setq magit-commit-ask-to-stage t)
  (setq magit-push-arguments '("--force-with-lease"))
  (setq magit-clone-arguments '("--recurse-submodules"))
  (setq magit-fetch-arguments '("--recurse-submodules"))
  (setq magit-pull-arguments '("--recurse-submodules"))
  )

;;  Visual line mode
(setq-default fill-column 100)
(setq global-visual-mode t)

;; ----------------------------------------
;; Projectile
;; Use-package to setup projectile
(use-package projectile
  :ensure t
  :init
  (projectile-mode)
  :config
  (setq projectile-completion-system 'ivy)
  (setq projectile-indexing-method 'alien)
  :bind-keymap
  ("C-c p" . projectile-command-map))

;; Optional: Install and integrate counsel in projectile
(use-package counsel-projectile
  :ensure t
  :config
  (counsel-projectile-mode))

;; Optional: Use the program 'fd' for faster searches
(use-package fd-dired
  :ensure t
  :config
  (setq projectile-generic-command "fd . -0"))

;; ----------------------------------------
;; org-mode
;;
;; Make the displayed image width smaller.
(setq org-image-actual-width 100)

;; ----------------------------------------
;; markdown
(use-package markdown-mode
  :ensure t
  :commands (markdown-mode gfm-mode)
  :mode (("\\.md\\'" . markdown-mode)
         ("\\.markdown\\'" . markdown-mode)
         ("\\.mdx\\'" . markdown-mode)
         ("README\\.md\\'" . gfm-mode))
  :init
  (setq markdown-command "multimarkdown"))


;; ----------------------------------------
;; org-mode
(use-package org
  :ensure t
  :config
  (define-key org-mode-map (kbd "C-c i d") 'org-id-get-create)
  (define-key org-mode-map (kbd "C-c o s") 'org-store-link)
  ;(add-hook 'org-mode-hook 'linum-mode)
  )


(defvar sjb/org-babel-languages
  '("groovy" "awk" "C" "cpp" "calc" "shell" "clojure" "css" "D" "ditaa"
    "emacs-lisp" "elisp" "eshell" "F90" "forth" "gnuplot" "screen" "sed"
    "dot" "haskell" "java" "julia" "latex" "ly" "lisp" "lua" "makefile"
    "matlab" "max" "js" "ocaml" "octave" "org" "perl" "plantuml" "processing" "python"
    "R" "ruby" "sass" "scheme" "sql" "sqlite")
  "A list of supported Org Babel languages.")

(defun sjb/insert-src-block ()
  "Insert an Org-mode src block with a language selection using Helm."
  (interactive)
  (helm :sources
        (helm-build-sync-source "Org Babel Languages"
          :candidates sjb/org-babel-languages
          :action (lambda (lang)
                    (insert "#+BEGIN_SRC " lang "\n\n#+END_SRC")
                    (forward-line -1))
          :candidate-number-limit 9999))
  (org-edit-src-code))

;; Set the keybinding for sjb/insert-src-block
(define-key org-mode-map (kbd "C-c o b") 'sjb/insert-src-block)

;; ----------------------------------------
;; org mode babel python

(require 'ob-python)
(add-to-list 'org-babel-load-languages '(python . t))
(setq org-confirm-babel-evaluate nil)
(setq python-shell-exec-path "/opt/homebrew/bin/python3")


(defun call-helm-occur (query)
  "Passes QUERY to helm-occur using `isearch-string'."
  (let ((isearch-string query))
    (call-interactively 'helm-occur-from-isearch)))


(defun sjb/occur-ai-blocks ()
  "Search for a specific string using helm-occur."
  (interactive)
  (call-helm-occur "begin_ai")
  )

(define-key org-mode-map (kbd "C-c h a") 'sjb/occur-ai-blocks)


;; ----------------------------------------
(defun google-region (start end)
  "Search Google with the selected text from START to END."
  (interactive "r")
  (let ((query (buffer-substring-no-properties start end)))
    (browse-url (concat "https://www.google.com/search?q="
                        (url-hexify-string query)))))

(global-set-key (kbd "C-c g r") 'google-region)

;; Use use-package to install ef-themes
(use-package ef-themes
  :ensure t)

;; (load-theme 'ef-tritanopia-dark t)

;; Iosevka font size 18
(set-face-attribute 'default nil
                    :font "Iosevka"
                    :weight 'regular
                    :height 180)




;; Remove the system bell
(setq ring-bell-function 'ignore)


(global-visual-line-mode t)

;; ----------------------------------------
(defun pandoc-convert-region (start end)
  (interactive "r")
  (let ((input-fmts '("commonmark"
                      "docbook"
                      "docx"
                      "epub"
                      "haddock"
                      "html"
                      "json"
                      "latex"
                      "markdown"
                      "markdown_github"
                      "markdown_mmd"
                      "markdown_phpextra"
                      "markdown_strict"
                      "mediawiki"
                      "native"
                      "odt"
                      "opml"
                      "org"
                      "rst"
                      "t2t"
                      "textile"
                      "tikiwiki"
                      "twiki"
                      "vimwiki"))
        (output-fmts '("asciidoc"
                       "beamer"
                       "commonmark"
                       "context"
                       "docbook"
                       "docx"
                       "dokuwiki"
                       "epub"
                       "epub3"
                       "fb2"
                       "haddock"
                       "html"
                       "html5"
                       "icml"
                       "info"
                       "json"
                       "latex"
                       "man"
                       "markdown"
                       "markdown_github"
                       "markdown_mmd"
                       "markdown_phpextra"
                       "markdown_strict"
                       "mediawiki"
                       "native"
                       "odt"
                       "opendocument"
                       "opml"
                       "org"
                       "pdf"
                       "plain"
                       "revealjs"
                       "rst"
                       "rtf"
                       "s5"
                       "slideous"
                       "slidy"
                       "texinfo"
                       "textile")))

    (let ((input-fmt (helm :sources (helm-build-sync-source "Input format"
                                       :candidates input-fmts
                                       :fuzzy-match t)
                           :buffer "*helm pandoc input*"
                           :input "markdown"))
          (output-fmt (helm :sources (helm-build-sync-source "Output format"
                                         :candidates output-fmts
                                         :fuzzy-match t)
                            :buffer "*helm pandoc output*"
                            :input "org")))
      (shell-command-on-region
       start end
       (format "pandoc -f %s -t %s" input-fmt output-fmt) ; Pandoc command
       (current-buffer) ; Output replaces highlighted text
       t ; Replace the highlighted text
       "*Pandoc Error Buffer*"
       t) ; Show error buffer if any errors occur
      (message "Converted from %s to %s using Pandoc" input-fmt output-fmt))))



(use-package typescript-mode
  :ensure t
  :mode ("\\.ts\\'" . typescript-mode)
  :config
  ;; Ensure flyspell is loaded to prevent warnings
  (with-eval-after-load 'flyspell
    (require 'flyspell)))

(use-package vterm
    :ensure t)

(use-package ellama
  :ensure t
  :pin melpa
  :config
  (setopt ellama-language "English")
  ;; Ensure info is loaded to prevent warnings
  (with-eval-after-load 'ellama
    (require 'info nil t)))


(require 'llm-ollama)

  ;; ;; Predefined llm providers for interactive switching.
  ;; ;; You shouldn't add ollama providers here - it can be selected interactively
  ;; ;; without it. It is just example.
  ;; (setopt ellama-providers
  ;; 		  '(("zephyr" . (make-llm-ollama
  ;; 						 :chat-model "zephyr:7b-beta-q6_K"
  ;; 						 :embedding-model "zephyr:7b-beta-q6_K"))
  ;; 			("mistral" . (make-llm-ollama
  ;; 						  :chat-model "mistral:7b-instruct-v0.2-q6_K"
  ;; 						  :embedding-model "mistral:7b-instruct-v0.2-q6_K"))
  ;; 			("mixtral" . (make-llm-ollama
  ;; 						  :chat-model "mixtral:8x7b-instruct-v0.1-q3_K_M-4k"
  ;; 						  :embedding-model "mixtral:8x7b-instruct-v0.1-q3_K_M-4k"))))

(use-package spacemacs-theme
  :ensure t
  :pin melpa
)

;; Remove dracula-theme due to compilation warnings and old package format
;; (use-package dracula-theme
;;   :ensure t
;;   :pin melpa
;; )

;; --------------------------------------------------------------------------------
(global-set-key (kbd "C-c <left>")  'windmove-left)
(global-set-key (kbd "C-c <right>") 'windmove-right)
(global-set-key (kbd "C-c <up>")    'windmove-up)
(global-set-key (kbd "C-c <down>")  'windmove-down)
(global-set-key (kbd "C-c C-<left>")  'previous-buffer)
(global-set-key (kbd "C-c C-<right>") 'next-buffer)

;; Please note that based on your Emacs setup, some of these key-bindings may interfere with other commands.

;; --------------------------------------------------------------------------------
(add-hook 'prog-mode-hook 'display-line-numbers-mode)



;; --------------------------------------------------------------------------------
;; LOAD A THEME
;;  - this changes based on my mood
;; (load-theme 'ef-tritanopia-dark t)
;; (load-theme 'spacemacs-dark t)
(load-theme 'modus-vivendi-deuteranopia t)

;; ----------------------------------------
(custom-set-variables
 ;; custom-set-variables was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(custom-safe-themes
   '("7f1d414afda803f3244c6fb4c2c64bea44dac040ed3731ec9d75275b9e831fe5"
     "47e6f8c23eaea064b89ed1361b5824ee4f9562a8c4a30774ee9ee69f9b9d4f69"
     "4c56af497ddf0e30f65a7232a8ee21b3d62a8c332c6b268c81e9ea99b11da0d3"
     "bbb13492a15c3258f29c21d251da1e62f1abb8bbd492386a673dcfab474186af"
     "a0997c8cd72b848c675e66531265b68845cfdb222b32762ac8773c1dc957d10a"
     "0876d47617ccbcc64c3e9fe02cb24e51b95b952fd00b1440fa56784f5d8da33f"
     "5b338bbf32cb7c1d6d1f95687eb680ab62b8ebbb1f8a9602aeecb93ca4d02012"
     "e81236f05db769345b24f7e505712062780ddbcabc8269ef6bd57f4de5279eb2"
     "a1c18db2838b593fba371cb2623abd8f7644a7811ac53c6530eebdf8b9a25a8d"
     "0340489fa0ccbfa05661bc5c8c19ee0ff95ab1d727e4cc28089b282d30df8fc8"
     "dd242bed313330377a4d7c10b2ffe661c63cb481faed311f1b7859b5c571bef8"
     "17bd04719213ed7482ce37d8207f3618f55a81babe56484851ea5951ced383ef"
     "6f5bdd8dd506365a61c9fbfb430b58e7908796fe20d34e675ec9848b67e62350"
     "c171012778b7cf795ac215b91e1ecab8e3946738d03095397a790ed41e0a3386"
     "f5661fd54b1e60a4ae373850447efc4158c23b1c7c9d65aa1295a606278da0f8"
     "0af489efe6c0d33b6e9b02c6690eb66ab12998e2649ea85ab7cfedfb39dd4ac9"
     "c7c8e1670866772a055b0577027095b933057ed11ebdcccf44bae7e3756eacc0"
     "aa9cef5b1223e245e4992029e1976333574ab9c79b7a74a2d26e929f9f76730d"
     "2a9eb9743efe8a3602a90ef564b763f76cc9ecba73ea1f075ce3981bef7fa653"
     "bb979d408eee95bbccdbda45bb0e4be8d55e4fc3d6f8739decafa82e6df93532"
     "9137616c4eaa9c8b6bec92ea579c471c0bca7201d53b48a3f216589028feb3f6"
     "1175341268a5d362c2564ece56194026f693efc368bc00c816144f6534bcd3b5"
     "603a831e0f2e466480cdc633ba37a0b1ae3c3e9a4e90183833bc4def3421a961"
     "7fd8b914e340283c189980cd1883dbdef67080ad1a3a9cc3df864ca53bdc89cf"
     "b4b3c720a4ef5baa8e01645085920aceaf17bac9122da24069821a21704a8917"
     "58264887d7ab17702ef85bbd96e11bd7f613622ff9c63990be860b958c978f09"
     "3d94d6d1a1c23113a60c8496c9aed094dbc2695f219e8127bb168d17b1e6dab3"
     "9ce97fbdb9dce917e2c0302ceb21f2db44e7b8e03aa09cc05de82af9af48be25"
     "177c33084a296a033f17e842f3ea98c6ca845ea8a340a8dc3757e41a08080804"
     "73100aea533015f28f08a490fed2ad4b73c51fbfe8535a61c116e680f85f1910"
     "5f8cd5196811710aac845319711cba9d87529db58e8b0f4c99ef934cad45ea58"
     "98ac0ec515aae4cea1bc6a4ed6ea9f98912c58cace41e484e2ec5a4c51890159"
     "fa2b58bb98b62c3b8cf3b6f02f058ef7827a8e497125de0254f56e373abee088"
     "fe1c13d75398b1c8fd7fdd1241a55c286b86c3e4ce513c4292d01383de152cb7"
     "bffa9739ce0752a37d9b1eee78fc00ba159748f50dc328af4be661484848e476" default))
 '(package-selected-packages nil))
(custom-set-faces
 ;; custom-set-faces was added by Custom.
 ;; If you edit it by hand, you could mess it up, so be careful.
 ;; Your init file should contain only one such instance.
 ;; If there is more than one, they won't work right.
 '(default ((t (:family "Victor Mono" :foundry "nil" :slant normal :weight regular :height 180 :width normal))))
 '(org-level-1 ((t (:inherit modus-themes-heading-1 :foreground "Cyan")))))
(put 'downcase-region 'disabled nil)
(put 'upcase-region 'disabled nil)
