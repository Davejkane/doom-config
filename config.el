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
      "s-j" #'+vterm/toggle
      "s-w" #'write-mode)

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

(use-package! olivetti
  :config
  (setq olivetti-style 'fancy      ; fringes outside, margins inside
        olivetti-margin-width 12   ; paper-coloured gutter each side
        olivetti-body-width 80)
  (set-face-attribute 'olivetti-fringe nil :background "#3A404B"))

(use-package! typewriter
  :config
  (setq typewriter-fill-column 80)
  (setq typewriter-recenter t)
  (setq typewriter-warning-bell-offset 6))

(use-package! selectric-mode
  :config
  (setq selectric-ping-offset 6))

(defvar +write-mode-previous-themes nil
  "Themes that were enabled before `write-mode' switched to the paper theme.")

(defvar +write-mode-saved-faces nil
  "Alist of (FACE ATTR VALUE) saved before entering write-mode's paper theme.")

(defun +write-mode--save-face (face attr)
  (push (list face attr (face-attribute face attr nil t)) +write-mode-saved-faces))

(defun +write-mode-enable-paper-theme ()
  (setq +write-mode-previous-themes custom-enabled-themes)
  (setq +write-mode-saved-faces nil)
  (+write-mode--save-face 'default :background)
  (+write-mode--save-face 'hl-line :background)
  (+write-mode--save-face 'olivetti-fringe :background)
  (mapc #'disable-theme custom-enabled-themes)
  (load-theme 'doom-gruvbox-light t)
  (set-face-attribute 'default nil :background "#F7F6F1")
  (set-face-attribute 'hl-line nil :background "#F7F6F1")
  (set-face-attribute 'olivetti-fringe nil :background "#EAE7DA"))

(defun +write-mode-restore-theme ()
  (mapc #'disable-theme custom-enabled-themes)
  (dolist (theme (reverse +write-mode-previous-themes))
    (enable-theme theme))
  (pcase-dolist (`(,face ,attr ,value) +write-mode-saved-faces)
    (set-face-attribute face nil attr value)))

(defvar-local +write-mode-smartparens-was-on nil
  "Whether `smartparens-mode' was on before `write-mode' turned it off.")

(defun +write-mode-disable-smartparens ()
  (setq +write-mode-smartparens-was-on (bound-and-true-p smartparens-mode))
  (smartparens-mode -1))

(defun +write-mode-restore-smartparens ()
  (when +write-mode-smartparens-was-on
    (smartparens-mode 1))
  (setq +write-mode-smartparens-was-on nil))

(defvar-local +write-mode-show-paren-was-on nil
  "Whether `show-paren-mode' was on in this buffer before `write-mode' turned it off.")

(defun +write-mode-disable-show-paren ()
  (setq +write-mode-show-paren-was-on (bound-and-true-p show-paren-mode))
  (show-paren-local-mode -1))

(defun +write-mode-restore-show-paren ()
  (when +write-mode-show-paren-was-on
    (show-paren-local-mode 1))
  (setq +write-mode-show-paren-was-on nil))

(defvar-local +write-mode-saved-mode-line-format nil
  "The buffer's `mode-line-format' before `write-mode' replaced it.")

(defvar-local +write-mode-session-start-time nil
  "Time write-mode was last turned on in this buffer, from `current-time'.")

(defvar-local +write-mode-session-start-words 0
  "Word count of the buffer when write-mode was last turned on.")

(defvar-local +write-mode-session-timer nil
  "Timer that refreshes the modeline every second so the session clock
ticks even when not typing.")

(defun +write-mode--format-duration (seconds)
  "Format SECONDS as MM:SS."
  (format "%02d:%02d" (/ seconds 60) (% seconds 60)))

(defun +write-mode--mode-line ()
  "Modeline string: total words, words added this session, session time."
  (let* ((total (count-words (point-min) (point-max)))
         (session-words (- total +write-mode-session-start-words))
         (elapsed (if +write-mode-session-start-time
                      (floor (float-time (time-since +write-mode-session-start-time)))
                    0)))
    (format " Total Words: %d   Session Words: %d   Session Time: %s"
            total session-words (+write-mode--format-duration elapsed))))

(defun +write-mode-start-session-timer ()
  "Start a per-second timer that keeps the session clock live.

`:eval' mode-line constructs only refresh on redisplay, which normally
happens after each command -- with no typing, redisplay wouldn't
happen and the clock would appear frozen.  The timer periodically
forces a refresh instead.  Cancels itself once the buffer is dead or
`write-mode' is no longer on, in case it's ever left running past
`+write-mode-stop-session-timer'."
  (let* ((buf (current-buffer))
         (timer nil))
    (setq timer
          (run-at-time
           1 1
           (lambda ()
             (if (buffer-live-p buf)
                 (with-current-buffer buf
                   (if write-mode
                       (force-mode-line-update)
                     (cancel-timer timer)))
               (cancel-timer timer)))))
    (setq +write-mode-session-timer timer)))

(defun +write-mode-stop-session-timer ()
  (when +write-mode-session-timer
    (cancel-timer +write-mode-session-timer)
    (setq +write-mode-session-timer nil)))

(defun +write-mode-enable-word-count-modeline ()
  (setq +write-mode-saved-mode-line-format mode-line-format)
  (setq +write-mode-session-start-time (current-time))
  (setq +write-mode-session-start-words (count-words (point-min) (point-max)))
  (+write-mode-start-session-timer)
  (setq mode-line-format '((:eval (+write-mode--mode-line))))
  (force-mode-line-update))

(defun +write-mode-restore-modeline ()
  (+write-mode-stop-session-timer)
  (setq mode-line-format +write-mode-saved-mode-line-format)
  (force-mode-line-update))

(defvar write-mode-spacing 1.5
  "Line height multiplier while `write-mode' is active.

For example, 1.5 makes lines one and a half times their normal
height.  `write-mode' converts this to the `line-spacing' value needed
to produce that height (`line-spacing' is additional space on top of
the normal height, so a multiplier below 1 can't be honored -- it's
clamped to the normal height instead) and restores your original
`line-spacing' when you leave write-mode.")

(defvar-local +write-mode-saved-line-spacing nil
  "The buffer's `line-spacing' before `write-mode' changed it.")

(defun +write-mode-enable-spacing ()
  (setq +write-mode-saved-line-spacing line-spacing)
  (setq-local line-spacing (max 0 (1- write-mode-spacing))))

(defun +write-mode-restore-spacing ()
  (setq-local line-spacing +write-mode-saved-line-spacing))

(defvar-local +write-mode-saved-cursor-type t
  "The buffer's `cursor-type' before `write-mode' changed it.")

(defun +write-mode-enable-cursor ()
  "Switch to a bar cursor for the duration of write-mode.

Any cursor shape is drawn within the display line's full allocated
height, which includes `write-mode-spacing''s added `line-spacing' --
confirmed by testing both `box' and `bar': neither's height can be
decoupled from the line height, and `cursor-type' has no option for an
explicit height on a vertical bar (only `(bar . WIDTH)', which is
width only; height is only configurable on the very different-looking
`hbar'). A bar is still a worthwhile improvement over the default box
-- much slimmer and less visually jarring -- even though it doesn't
fully solve the height."
  (setq +write-mode-saved-cursor-type cursor-type)
  (setq-local cursor-type 'bar))

(defun +write-mode-restore-cursor ()
  (setq-local cursor-type +write-mode-saved-cursor-type))

(define-minor-mode write-mode
  "Turn on visual-line-mode, olivetti-mode and flyspell-mode together."
  :init-value nil
  :lighter " Writing"
  (if write-mode
      (progn
        (olivetti-mode 1)
        (typewriter-mode 1)
        (evil-mode -1)
        (display-line-numbers-mode -1)
        (selectric-mode 1)
        (flyspell-mode 1)
        (+write-mode-disable-smartparens)
        (+write-mode-disable-show-paren)
        (+write-mode-enable-word-count-modeline)
        (+write-mode-enable-spacing)
        (+write-mode-enable-cursor)
        (+write-mode-enable-paper-theme))
    (olivetti-mode -1)
    (typewriter-mode -1)
    (evil-mode 1)
    (display-line-numbers-mode 1)
    (selectric-mode -1)
    (flyspell-mode -1)
    (+write-mode-restore-smartparens)
    (+write-mode-restore-show-paren)
    (+write-mode-restore-modeline)
    (+write-mode-restore-spacing)
    (+write-mode-restore-cursor)
    (+write-mode-restore-theme)))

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
