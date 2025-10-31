;;; sparkly.el --- Create multiline sparks ▁▂▆▄▃▇▅  -*- lexical-binding: t -*-

;; SPDX-FileCopyrightText: © flandrew <https://flandrew.srht.site/listful>

;;---------------------------------------------------------------------------
;; Author:    flandrew
;; Created:   2023-11-12
;; Updated:   2025-10-31
;; Keywords:  extensions
;; Homepage:  <https://flandrew.srht.site/listful/software.html>
;;---------------------------------------------------------------------------
;; Package-Version:  0.3-git
;; Package-Requires: ((emacs "25.1") (dash "2.18") (s "1.4"))
;;---------------------------------------------------------------------------

;; SPDX-License-Identifier: GPL-3.0-or-later

;; This file is free software; you can redistribute it and/or modify
;; it under the terms of the GNU General Public License as published
;; by the Free Software Foundation, either version 3 of the License,
;; or (at your option) any later version.
;;
;; This file is distributed in the hope that it will be useful,
;; but WITHOUT ANY WARRANTY; without even the implied warranty of
;; MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
;; GNU General Public License for more details.
;;
;; You should have received a copy of the GNU General Public License
;; along with this file. If not, see <https://www.gnu.org/licenses/>.

;;; Commentary:
;;
;; With Sparkly you can create multiline sparks:
;;
;;      ▆  ▅▂       ▂  ▄    ▇▁   █     ▃
;;      █▅ ██       █  █ ▇▇ ██ ▃ █  ▃  █▅
;;      ██▄██▃▅▇▁▆▅▃██▁█ ██▅██ █ ██▇█  ██
;;   ▁▅▅████████████████▆█████▃█▇█████▂██▂
;;
;;;; For all the details, please do see the README
;;
;; Open it easily with:
;;   (find-file-read-only "README.org")   <--- C-x C-e here¹
;;
;; or from any buffer:
;;   M-x sparkly-see-readme
;;
;; or read it online:
;;   <https://flandrew.srht.site/listful/sw-emacs-sparkly.html>
;;
;; ¹ or the key that ‘eval-last-sexp’ is bound to, if not C-x C-e.
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



;;; Code:
;;;; Libraries

(require 's)
(require 'dash)      ; ‘-iota’, therefore 2.18+
(require 'lisp-mnt)  ; ‘lm-summary’, ‘lm-homepage’, ‘lm-version’, ‘lm-header’


;;;; Package metadata

(defvar sparkly--name "Sparkly")

(defvar sparkly--dot-el
  (format "%s.el" (file-name-sans-extension (eval-and-compile
                                              (or load-file-name
                                                  buffer-file-name)))))
(defvar sparkly--readme-org
  (expand-file-name "README.org" (file-name-directory sparkly--dot-el)))

(defvar sparkly--summary  (lm-summary   sparkly--dot-el))
(defvar sparkly--homepage (lm-homepage  sparkly--dot-el))
(defvar sparkly--version  (lm-with-file sparkly--dot-el
                            (or (lm-header "package-version")
                                (lm-version))))


;;;; Customizable variables

(defgroup sparkly nil
  (format "%s." sparkly--summary)
  :group 'extensions
  :link  '(emacs-library-link :tag "Lisp file" "sparkly.el")
  :link  `(file-link :tag "README.org" ,sparkly--readme-org)
  :link  `(url-link  :tag "Homepage"   ,sparkly--homepage))

(defcustom sparkly-bars-user nil
  "User-defined default string for spark steps.
If non-nil, it'll always override ‘sparkly-bars-preset’."
  :package-version '(sparkly "0.3.0")
  :type 'string)


;;;; Other variables

(defvar sparkly-bars-preset "_▁▂▃▄▅▆▇█"
  "Preset default string to represent spark steps.")

(defvar sparkly-bars nil
  "Actual string that will be used to represent spark steps.
This variable should not be directly changed. Rather, it should be
let-bound around spark-generating code when modification is desired.")


;;;; Functions
;;;;; Description macro

(defmacro sparkly--describe (str)
  "Describe with string STR the contents under this heading.
Think of it as a docstring for the headings of your elisp files.
For the full docstring, look for ‘orgreadme-fy-describe’ in the
package ‘orgreadme-fy’."
  (declare (indent 0))
  (unless (stringp str)
    (user-error "‘sparkly--describe’ must receive a string")))


;;;;; Vertical multiline sparks

(sparkly--describe
  "Given a list, create its corresponding vertical multiline sparks.
- ‘sparkly-vi’ inserts the string
- ‘sparkly-vs’ returns the string")

(defun sparkly-vi (list &rest args)
  "Insert vertical sparks from LIST at line below point.
Return nil.

Optional key–value ARGS may be passed. See ‘sparkly-vs’ for KEYS.

If ‘aggressive-indent-mode’ is on, turn it off while inserting.
Autodetect where point is before inserting, and open lines
accordingly.

\(fn LIST &optional KEY-1 VALUE-1 KEY-2 VALUE-2 ...)"
  (sparkly--smart-insert (apply #'sparkly-vs list args)))

(defun sparkly-vs (list &rest args)
  "Create vertical multiline sparks string from LIST.
All elements of LIST must be numbers. Negative ones will be
flattened to zero.

Optional key–value ARGS may be passed.

The following KEYS are available:

  | KEY    | Explanation                        | Default   |
  |--------+------------------------------------+-----------|
  | `:fac' | Stretching factor                  | 0.125     |
  | `:lns' | Number of lines                    | nil       |
  | `:fit' | Whether to round up                | nil       |
  | `:lim' | Maximum number of lines            | nil       |
  |--------+------------------------------------+-----------|
  | `:wrp' | Wrap spark at this width           | nil (∞)   |
  | `:wsp' | Empty lines between wrapped sparks | nil (0)   |
  | `:bar' | String to represent spark steps    | _▁▂▃▄▅▆▇█ |


Constraints:
- `:fac' and `:lns' are mutually exclusive
- values of `:fac', `:lns', and `:lim' must be positive numbers
- values of `:wrp' and `wsp' must be non-negative integers
- value of `:fit' must be a boolean


Details:
- `:fac' is a stretching factor to apply to all numbers of the list.

- `:lns' is the exact number of lines to be occupied by the maximum
  number of the list.

- `:fit' is whether to round up `:lns' to the next integer.

- `:lim' is the maximum number of lines allowed;
  this is particularly useful if the input is variable and you want
  to impose a ceiling on how many lines it might end up displaying.

- `:wrp' is the maximum width of the spark block; if 0, or nil, or
  larger than the spark width, there won't be wrapping.

- `:wsp' is the number of empty lines to add between each wrapped spark.

- `:bar' is a string to represent spark steps.


Here's how these values are parsed from input:
- First, if `:lns' is nil, then:
  - If `:fac' is nil, set it to ⅛ (= .125).
  - Set `:lns' as (* max `:fac'), where max is the LIST's maximum.

- Then, if `:fit' is t, round up `:lns' to the next integer.

- Then, if `:lim' is non-nil, set `:lns' to the minimum value between
  `:lim' and `:lns'.

- Finally, set `:fac' to (/ `:lns' max 1.0)

This value of `:fac' is then applied to all the numbers.

Sparks will be represented by the first non-nil value in this list:
  (sparkly-bars  bar  sparkly-bars-user  sparkly-bars-preset)

The last has value \"_▁▂▃▄▅▆▇█\" and the others start as nil. So:
- Customizable ‘sparkly-bars-user’ can be set to override the preset.
- Passing `:bar' as sparkly argument will override both.
- And let-binding ‘sparkly-bars’ will override all the three.

One advantage of this last one is that it can be wrapped around several
sparkly expressions. This is particularly useful when modifying it for
‘sparkly-stats-report’ (from sparkly-stats package), which see.

\(fn LIST &optional KEY-1 VALUE-1 KEY-2 VALUE-2 ...)"
  (if (null list) ""
    (-let [(lns fac wrp wsp bar) (apply #'sparkly--parse list args)]
      (let* ((barwid (1- (length bar)))              ; 1- number of glyphs
             (barzer (substring bar 0 1))            ; first glyph: the zero
             (baremp (concat " " (substring bar 1))) ; first glyph made " "
             (num2ls (lambda (num)
                       (let ((norm (round (* barwid fac num))))
                         (--map (number-to-string
                                 (let ((Δ (- norm (* barwid it))))
                                   (if (>= Δ barwid) barwid (if (<= Δ 0) 0 Δ))))
                                (-iota (ceiling lns))))))
             (sparkl (-map num2ls list))
             (sparkn (apply #'-zip-lists sparkl))
             (sparka (-zip-pair (-map #'number-to-string (-iota (1+ barwid)))
                                (-map #'string baremp)))
             (sparks (--map (s-replace-all sparka (s-join "" it))
                            sparkn))
             (linlen (length (car sparks))))
        ;; The bottom line (and only it) will have the 0s replaced
        (setcar sparks (s-replace " " barzer (car sparks)))
        (setq sparks (nreverse sparks))
        ;; We can now possibly wrap, remove trailing spaces, and finish
        (when (or (null wrp) (= wrp 0) (> wrp linlen))
          (setq wrp linlen))
        (s-trim-right
         (with-output-to-string
           (dolist (sub (sparkly--partition-steps linlen wrp))
             (dolist (lin sparks)
               (princ (s-trim-right (apply #'substring lin sub)))
               (terpri))
             (dotimes (_i (or wsp 0)) (terpri)))))))))

(defun sparkly--partition-steps (len wrp)
  "Create partition steps for string length LEN and wrapping at WRP."
  (let ((max (* wrp (/ (1- len) wrp))))
    (-partition-all-in-steps 2 1 (number-sequence 0 max wrp))))

(defun sparkly--parse (list &rest args)
  "Parse LIST. Return (LNS FAC WRP WSP BAR).
Optional key–value ARGS may be passed. See ‘sparkly-vs’ for KEYS.
\n(fn LIST &optional KEY-1 VALUE-1 KEY-2 VALUE-2 ...)"
  (-let [(&plist :fac :fit :lim :lns :wrp :wsp :bar) args]
    ;; Check for errors
    (or (listp    list) (error "%s must be a list"    list))
    (or (booleanp  fit) (error "%s must be a boolean" :fit))
    (and lns fac (error "%s and %s are mutually exclusive params" :lns :fac))
    (--each `((:lns ,lns) (:fac ,fac) (:lim ,lim))
      (-let [(k v) it]
        (or (null v)
            (and (numberp v) (> v 0))
            (error "%s, if given, must be a positive number" k))))
    (--each `((:wrp ,wrp) (:wsp ,wsp))
      (-let [(k v) it]
        (or (null v)
            (and (integerp v) (>= v 0))
            (error "%s, if given, must be a non-negative integer" k))))
    (or (null bar) (stringp bar)
        (error "%s, if given, must be a string" :bar))
    ;; Produce output
    (let ((max (-max list)))
      (setq bar (or sparkly-bars bar sparkly-bars-user sparkly-bars-preset))
      (or   fac (setq fac (/ 1.0 (1- (length bar)))))
      (or   lns (setq lns (if (= max 0) 1 (* max fac))))
      (when fit (setq lns (ceiling lns)))
      (when lim (setq lns (min lim lns)))
      (when (> max 0) (setq fac (/ lns max 1.0)))
      (list lns fac wrp wsp bar))))

(defun sparkly--smart-insert (string)
  "Insert STRING into line after point without indenting."
  (save-excursion
    (atomic-change-group
      (unless (bolp) (forward-line))
      (unless (eolp) (open-line 1))
      (if (and (fboundp 'aggressive-indent-mode)
               (bound-and-true-p aggressive-indent-mode))
          (prog2
              (aggressive-indent-mode -1)
              (insert string)
            (aggressive-indent-mode 1))
        (insert string)))))


;;;; Commands
;;;;; See README

(sparkly--describe
  "Commands to open sparkly's README.org. Optionally, find things in it.")

;;;###autoload
(defun sparkly-see-readme (&optional heading narrow)
  "Open sparkly's README.org file.
Search for the file in sparkly.el's directory.

If found, open it read-only.

If optional argument HEADING is passed, try to navigate to the
heading after opening it. HEADING should be a string.

If optional argument NARROW is non-nil, narrow to that heading.
This argument has no effect if HEADING is nil or not found."
  (interactive)
  (let ((readme sparkly--readme-org))
    (if (file-exists-p readme)
        (let ((pr (make-progress-reporter
                   (format "Opening %s ... "
                           (abbreviate-file-name readme)))))
          (find-file-read-only readme)
          (when heading
            (sparkly--goto-org-heading heading narrow))
          (progress-reporter-done pr))
      (message "Couldn't find %s's README.org" sparkly--name))))

;;;###autoload
(defun sparkly-see-news ()
  "See the News in sparkly's README.org file."
  (interactive)
  (sparkly-see-readme "News" 'narrow)
  (sparkly--display-org-subtree))

(defun sparkly--display-org-subtree ()
  "Selectively display org subtree."
  (let ((cmds '(outline-hide-subtree
                outline-show-children
                outline-next-heading
                outline-show-branches)))
    (and (fboundp (nth 0 cmds))
         (fboundp (nth 1 cmds))
         (fboundp (nth 2 cmds))
         (fboundp (nth 3 cmds))
         (mapc #'funcall cmds))))

(defun sparkly--goto-org-heading (heading &optional narrow)
  "Navigate to org HEADING and optionally NARROW to it."
  (let* ((hrx (format "^[*]+ %s" heading))
         (pos (save-match-data
                (save-excursion
                  (save-restriction
                    (widen)
                    (goto-char (point-max))
                    (re-search-backward hrx nil t 1))))))
    (when pos
      (widen)
      (goto-char pos)
      (if (and narrow (fboundp 'org-narrow-to-subtree))
          (org-narrow-to-subtree)
        (recenter-top-bottom 1))
      (when (fboundp 'outline-show-subtree)
        (outline-show-subtree))
      (when (fboundp 'org-flag-drawer)
        (save-excursion
          (forward-line 1)
          (org-flag-drawer t))))))


;;;; Wrapping up

(provide 'sparkly)

;; Local Variables:
;; coding:                     utf-8
;; indent-tabs-mode:           nil
;; sentence-end-double-space:  nil
;; outline-regexp:             ";;;;* "
;; End:

;;; sparkly.el ends here
