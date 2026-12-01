;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

;; Place your private configuration here! Remember, you do not need to run 'doom
;; sync' after modifying this file!


;; Some functionality uses this to identify you, e.g. GPG configuration, email
;; clients, file templates and snippets. It is optional.
;; (setq user-full-name "John Doe"
;;       user-mail-address "john@doe.com")

;; Doom exposes five (optional) variables for controlling fonts in Doom:
;;
;; - `doom-font' -- the primary font to use
;; - `doom-variable-pitch-font' -- a non-monospace font (where applicable)
;; - `doom-big-font' -- used for `doom-big-font-mode'; use this for
;;   presentations or streaming.
;; - `doom-symbol-font' -- for symbols
;; - `doom-serif-font' -- for the `fixed-pitch-serif' face
;;
;; See 'C-h v doom-font' for documentation and more examples of what they
;; accept. For example:
;;
;;(setq doom-font (font-spec :family "Fira Code" :size 12 :weight 'semi-light)
;;      doom-variable-pitch-font (font-spec :family "Fira Sans" :size 13))
;;
;; If you or Emacs can't find your font, use 'M-x describe-font' to look them
;; up, `M-x eval-region' to execute elisp code, and 'M-x doom/reload-font' to
;; refresh your font settings. If Emacs still can't find your font, it likely
;; wasn't installed correctly. Font issues are rarely Doom issues!

;; There are two ways to load a theme. Both assume the theme is installed and
;; available. You can either set `doom-theme' or manually load a theme with the
;; `load-theme' function. This is the default:
(add-to-list 'default-frame-alist '(fullscreen . fullboth))

(setq doom-theme 'doom-one)

;; This determines the style of line numbers in effect. If set to `nil', line
;; numbers are disabled. For relative line numbers, set this to `relative'.
(setq display-line-numbers-type 'relative)

;; If you use `org' and don't want your org files in the default location below,
;; change `org-directory'. It must be set before org loads!
(setq org-directory "~/Dropbox/org/")

;; Change the leader key for insert mode.
(map! :i "C-." #'doom/leader)

(map! "s-b" #'treemacs
      "s-j" #'+vterm/toggle)

(map! :leader
      "SPC" #'save-buffer)

(map!
 (:map vterm-mode-map
       "C-c C-d" #'vterm--self-insert))

(general-define-key
 :keymaps '(normal visual visual-line)
 "h"            'avy-goto-char
 "H"            'backward-up-list
 "j"            'avy-goto-word-1
 "k"            'evil-scroll-down
 "K"            'evil-scroll-up
 "l"            'avy-goto-line
 "L"            'up-list
 )

(setq-default indicate-empty-lines nil)

(global-vi-tilde-fringe-mode -1)

(add-hook 'olivetti-mode-hook
          (lambda () (setq indicate-empty-lines nil)))

(use-package! treesit-auto
  :custom
  (treesit-auto-install 'prompt)
  :config
  (treesit-auto-add-to-auto-mode-alist 'all)
  (global-treesit-auto-mode))

(use-package! lsp-treemacs
  :config
  (lsp-treemacs-sync-mode 1))

;; pantsmith (~/el/pantsmith): fiction writing on an olivetti page.
;; s-w toggles pant-mode (forward-only drafting); s-e toggles smith-mode
;; (editing an org manuscript with its notes file alongside).
;; (The old write-mode.el is no longer loaded.)
(use-package! pant-mode
  :commands pant-mode
  :init
  (map! "s-w" #'pant-mode))

(use-package! smith-mode
  :commands (smith-mode smith-show-notes)
  :init
  (map! "s-e" #'smith-mode)
  :config
  (map! :map smith-mode-map
        :n "RET" #'smith-ret
        :m "]a"  #'smith-next
        :m "[a"  #'smith-prev
        :localleader
        (:prefix ("a" . "annotations")
         :desc "Annotate selection"  "a" #'smith-annotate
         :desc "Jump to note"        "j" #'smith-jump
         :desc "Follow mode"         "F" #'smith-follow-mode
         :desc "Show notes window"   "l" #'smith-show-notes
         :desc "Toggle markers"      "m" #'smith-show-markers
         :desc "Filter annotations"  "f" #'smith-filter
         :desc "Set type"            "t" #'smith-set-type
         :desc "Resolve / reopen"    "r" #'smith-resolve
         :desc "Delete annotation"   "d" #'smith-delete
         :desc "Repair annotations"  "o" #'smith-orphans
         :desc "Re-anchor to region" "A" #'smith-reanchor
         :desc "Cycle notes view"    "v" #'smith-notes-cycle-view)
        :map smith-notes-mode-map
        :n "RET" #'smith-notes-ret
        :localleader
        (:prefix ("a" . "annotations")
         :desc "Back to manuscript"  "b" #'smith-back
         :desc "Jump to passage"     "j" #'smith-jump
         :desc "Filter annotations"  "f" #'smith-filter
         :desc "Set type"            "t" #'smith-set-type
         :desc "Resolve / reopen"    "r" #'smith-resolve
         :desc "Delete annotation"   "d" #'smith-delete
         :desc "Repair annotations"  "o" #'smith-orphans
         :desc "Cycle notes view"    "v" #'smith-notes-cycle-view)))

;; Whenever you reconfigure a package, make sure to wrap your config in an
;; `with-eval-after-load' block, otherwise Doom's defaults may override your
;; settings. E.g.
;;
;;   (with-eval-after-load 'PACKAGE
;;     (setq x y))
;;
;; The exceptions to this rule:
;;
;;   - Setting file/directory variables (like `org-directory')
;;   - Setting variables which explicitly tell you to set them before their
;;     package is loaded (see 'C-h v VARIABLE' to look them up).
;;   - Setting doom variables (which start with 'doom-' or '+').
;;
;; Here are some additional functions/macros that will help you configure Doom.
;;
;; - `load!' for loading external *.el files relative to this one
;; - `add-load-path!' for adding directories to the `load-path', relative to
;;   this file. Emacs searches the `load-path' when you load packages with
;;   `require' or `use-package'.
;; - `map!' for binding new keys
;;
;; To get information about any of these functions/macros, move the cursor over
;; the highlighted symbol at press 'K' (non-evil users must press 'C-c c k').
;; This will open documentation for it, including demos of how they are used.
;; Alternatively, use `C-h o' to look up a symbol (functions, variables, faces,
;; etc).
;;
;; You can also try 'gd' (or 'C-c c d') to jump to their definition and see how
;; they are implemented.
