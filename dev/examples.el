;;; examples.el --- Examples/tests for Sparkly  -*- lexical-binding: t -*-

;; SPDX-FileCopyrightText: © flandrew <https://flandrew.srht.site/listful>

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
;; Examples-slash-regression-tests for Sparkly functions.
;;
;;;; Running the tests
;;
;;;;; From here
;;
;; To interactively run all examples as tests:
;;
;; 1. (eval-buffer)                   ;<--C-x C-e
;;
;; 2. then either:
;;       M-x sparkly-dev-run-all-tests
;;    or:
;;       M-x ert                      ; then add: "^sparkly-"
;;    or:
;;      (ert "^sparkly-")             ;<--C-x C-e
;;
;;    (See variable ‘ert-select-tests’ for other selectors,
;;     such as :new, :failed, etc.)
;;
;;;;; From the command line
;;
;; At the root of sparkly, execute:
;;
;;   ./run-tests.sh
;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;



;;; Code:
;;;; Libraries

(require 'exemplify-ert)
(require 'dash)
(require 'ert)
(require 'f)
(require 'sparkly (->> (f-this-file)  f-parent  f-parent
                       (f-expand "sparkly")))


;;;; Commands

(defun sparkly-dev-run-all-tests ()
  "Run all available ERT tests interactively."
  (interactive)
  (ert-run-tests-interactively "^sparkly-"))


;;;; Examples

(exemplify-ert sparkly-vs
  ;;;; The 4 fills half of the line: 4 = ½*8
  (sparkly-vs '(2 3 4))         => "▂▃▄"

  ;;;; Stretched so that 4 reaches the top of the line
  (sparkly-vs '(2 3 4) :fit t)  => "▄▆█"

  ;;;; Same as above, because automatically numlines=1
  (sparkly-vs '(2 3 4) :lns 1)  => "▄▆█"

  ;;;; Stretched to fill three lines
  (sparkly-vs '(2 3 4) :lns 3)  => "\
 ▂█
▄██
███"

  ;;;; Stretched to max-value-of-seq lines
  (sparkly-vs '(2 3 4) :fac 1)  => "\
  █
 ██
███
███"

  ;;;; The 9s automatically span to a second line
  (sparkly-vs '(3 1 4 1 5 9 2 6 5 3 5 8 9 7 9 3 2 3 8 4 6 2 6 4 3 3
                  8 3 2 7 9 5 0 2 8 8 4 1 9 7 1 6 9 3 9 9 3 7 5 1 0
                  5 8 2 0 9 7 4 9 4 4 5 9 2 3 0 7 8 1 6 4 0 6 2 8 6))
  => "\
     ▁      ▁ ▁               ▁       ▁   ▁ ▁▁         ▁  ▁   ▁
▃▁▄▁▅█▂▆▅▃▅██▇█▃▂▃█▄▆▂▆▄▃▃█▃▂▇█▅_▂██▄▁█▇▁▆█▃██▃▇▅▁_▅█▂_█▇▄█▄▄▅█▂▃_▇█▁▆▄_▆▂█▆"

  ;;;; Here it automatically uses 13 lines: 97 = (12+⅛)*8
  (sparkly-vs '(3 14 15 92 65 35 89 79 32 38 46 26 43
                  38 32 79 50 28 84 19 71 69 39 93 75
                  10 58 20 97 49 44 59 23 07 81 64 06))
  ;;;;                      ⮯
  => "\
                            ▁
   ▄  ▁                ▅    █
   █  █           ▄    █    █     ▁
   █  █▇       ▇  █    █▃   █     █
   █▁ ██       █  █ ▇▅ ██   █     █
   ██ ██       █  █ ██ ██ ▂ █  ▃  ██
   ██ ██       █▂ █ ██ ██ █ █▁ █  ██
   ██ ██  ▆ ▃  ██ █ ██ ██ █ ██▄█  ██
   ██▃██ ▆█ █▆ ██ █ ██▇██ █ ████  ██
   ████████▂█████▄█ █████ █ ████  ██
   ████████████████▃█████ █▄████▇ ██
 ▆▇██████████████████████▂███████ ██
▃████████████████████████████████▇██▆"

  ;;;; We can stretch it so that 97 reaches the top of the 13th line
  (sparkly-vs '(3 14 15 92 65 35 89 79 32 38 46 26 43
                  38 32 79 50 28 84 19 71 69 39 93 75
                  10 58 20 97 49 44 59 23 07 81 64 06)
              :fit t) ;;;;  ⮯
  => "\
   ▃                   ▄    █
   █  ▇           ▂    █    █
   █  █▅       ▅  █    █    █     ▇
   █  ██       █  █ ▄▂ ██   █     █
   █▆ ██       █  █ ██ ██   █     █▅
   ██ ██       █  █ ██ ██ ▆ █  ▇  ██
   ██ ██  ▁    █▆ █ ██ ██ █ █▅ █  ██
   ██ ██ ▁█ ▆▁ ██ █ ██▂██ █ ██▇█  ██
   ██▆██▂██ ██▂██ █ █████ █ ████  ██
   ████████▄█████▆█ █████ █ ████▁ ██
   ████████████████▄█████ █▅█████ ██
 ▇███████████████████████▃███████ ██
▃███████████████████████████████████▆"

  ;;;; Here we fit the max value (97) to exactly four lines
  (sparkly-vs '(3 14 15 92 65 35 89 79 32 38 46 26 43
                  38 32 79 50 28 84 19 71 69 39 93 75
                  10 58 20 97 49 44 59 23 07 81 64 06)
              :lns 4) ;;;;  ⮯
  => "\
   ▆  ▅▂       ▂  ▄    ▇▁   █     ▃
   █▅ ██       █  █ ▇▇ ██ ▃ █  ▃  █▅
   ██▄██▃▅▇▁▆▅▃██▁█ ██▅██ █ ██▇█  ██
▁▅▅████████████████▆█████▃█▇█████▂██▂"

  ;;;; Here we wrap the previous spark at a maximum width of 10
  (sparkly-vs '(3 14 15 92 65 35 89 79 32 38 46 26 43
                  38 32 79 50 28 84 19 71 69 39 93 75
                  10 58 20 97 49 44 59 23 07 81 64 06)
              :lns 4 :wrp 10)
  => "\
   ▆  ▅▂
   █▅ ██
   ██▄██▃▅
▁▅▅███████
     ▂  ▄
     █  █
▇▁▆▅▃██▁█
█████████▆
   ▇▁   █
▇▇ ██ ▃ █
██▅██ █ ██
█████▃█▇██
    ▃
 ▃  █▅
▇█  ██
███▂██▂"

  ;;;; Same, but wrapping at 20 and adding two lines between the pieces
  (sparkly-vs '(3 14 15 92 65 35 89 79 32 38 46 26 43
                  38 32 79 50 28 84 19 71 69 39 93 75
                  10 58 20 97 49 44 59 23 07 81 64 06)
              :lns 4 :wrp 20 :wsp 2)
  => "\
   ▆  ▅▂       ▂  ▄
   █▅ ██       █  █
   ██▄██▃▅▇▁▆▅▃██▁█
▁▅▅████████████████▆


   ▇▁   █     ▃
▇▇ ██ ▃ █  ▃  █▅
██▅██ █ ██▇█  ██
█████▃█▇█████▂██▂"

  ;;;; And here we fit it to a single line
  (sparkly-vs '(3 14 15 92 65 35 89 79 32 38 46 26 43
                  38 32 79 50 28 84 19 71 69 39 93 75
                  10 58 20 97 49 44 59 23 07 81 64 06)
              :lns 1) ;;;;  ⮯
  =>  "\
_▁▁█▅▃▇▇▃▃▄▂▄▃▃▇▄▂▇▂▆▆▃█▆▁▅▂█▄▄▅▂▁▇▅_"

  ;;;; You can have "natural" sizes with :fac 1
  (let* ((π float-pi)  ; 3.141592653589793
         (e float-e)   ; 2.718281828459045
         (m (* π e))   ; 8.539734222673566
         (s (+ π e))   ; 5.859874482048838
         (q (/ π e))   ; 1.155727349790922
         (d (- π e))   ; 0.423310825130748
         (l (list π e 0
                  m s 0
                  q d 0
                  4 2 0)))
    (sparkly-vs l :fac 1))
  => "\
   ▄
   █
   █
   █▇
   ██
▁  ██    █
█▆ ██    █
██ ██ ▁  ██
██_██_█▃_██_"

  ;;;; Wrapping removes any empty lines at the top of pieces,
  ;;;; which makes the output tight. For example:
  ;;;;; Here, the edges have many empty lines at their top
  (sparkly-vs '(10 15 18 4 19 8 27 45 1 4 1 4))
  => "\
       ▅
       █
      ▃█
  ▂ ▃ ██
▂▇█ █ ██
███▄████▁▄▁▄"

  ;;;;; But when wrapping, each piece is tightly packed
  (sparkly-vs '(10 15 18 4 19 8 27 45 1 4 1 4) :wrp 4)
  => "\
  ▂
▂▇█
███▄
   ▅
   █
  ▃█
▃ ██
█ ██
████
▁▄▁▄"

  ;;;;; Yet you can add empty lines between pieces, if you want
  (sparkly-vs '(10 15 18 4 19 8 27 45 1 4 1 4) :wrp 4 :wsp 1)
  => "\
  ▂
▂▇█
███▄

   ▅
   █
  ▃█
▃ ██
█ ██
████

▁▄▁▄"

  ;;;; Additional simple examples
  ;;;;; Naturally uses 2.5 lines
  (sparkly-vs '(5 10 20)) => "\
  ▄
 ▂█
▅██"

  ;;;;; Still 2.5 lines
  (sparkly-vs '(5 10 20) :lim 3) => "\
  ▄
 ▂█
▅██"

  ;;;;; Stretched to exactly 3
  (sparkly-vs '(5 10 20) :fit t) => "\
  █
 ▄█
▆██"
  (sparkly-vs '(5 10 20) :lns 3) => "\
  █
 ▄█
▆██"

  ;;;;; Compressed to exactly 2
  (sparkly-vs '(5 10 20) :lim 2) => "\
  █
▄██"
  (sparkly-vs '(5 10 20) :lns 2) => "\
  █
▄██"

  ;;;;; Compressed to exactly 1
  (sparkly-vs '(5 10 20) :lns 1) => "▂▄█"

  ;;;; Special cases
  ;;;;; Arg :lns need not be an integer
  (sparkly-vs '(1 6 2) :lns 1)    => "▁█▃"
  (sparkly-vs '(1 6 2) :lns .6)   => "▁▅▂"
  (sparkly-vs '(1 6 2) :lns .001) => "___"
  (sparkly-vs '(1 6 2) :lns (sqrt 2)) => "\
 ▃
▂█▄"  ;<-- max value 6 occupies ~√2 lines
  (sparkly-vs '(1 6 2) :lns float-pi) => "\
 ▁
 █
 █
▄██"  ;<-- max value 6 occupies ~π lines

  ;;;;; Empty list returns empty string
  (sparkly-vs '())         => ""
  (sparkly-vs '() :lns 2)  => ""
  (sparkly-vs '() :lim 2)  => ""
  (sparkly-vs '() :fit t)  => ""

  ;;;;; Negative numbers are flattened to zero...
  (sparkly-vs '(-5  2  4)) => "_▂▄"
  (sparkly-vs '( 2 -5  4)) => "▂_▄"
  (sparkly-vs '( 2  4 -5)) => "▂▄_"

  ;;;;; ...and zero shows as low line
  (sparkly-vs '( 0  2  4)) => "_▂▄"
  (sparkly-vs '( 2  0  4)) => "▂_▄"
  (sparkly-vs '( 2  4  0)) => "▂▄_"
  (sparkly-vs '( 0  0  0)) => "___"

  ;;;;; But you can override that — the whole bars, actually
  ;;;;;; by customizing sparkly-bars-user               (overrides _▁▂▃▄▅▆▇█)
  ;;       (no examples)                                sparkly-bars-preset^

  ;;;;;; by passing a value to :bar                          (overrides both)
  ;;;;;;; Default
  (sparkly-vs '(0 4 0 0 2 7 0))                                   => "_▄__▂▇_"
  ;;;;;;; Replace the zero: from "_" to " "
  (sparkly-vs '(0 4 0 0 2 7 0) :bar " ▁▂▃▄▅▆▇█")                  => " ▄  ▂▇"
  ;;;;;;; Replace the zero: from "_" to "."
  (sparkly-vs '(0 4 0 0 2 7 0) :bar ".▁▂▃▄▅▆▇█")                  => ".▄..▂▇."
  ;;;;;;; Replace the zero: from "_" to "▁" by removing the first
  (sparkly-vs '(0 4 0 0 2 7 0) :bar "▁▂▃▄▅▆▇█")                   => "▁▅▁▁▃█▁"
  ;;;;;;; Build it with 5 instead of 9
  (sparkly-vs '(0 4 0 0 2 7 0) :bar "_▂▄▆█")
  => "\
     ▆
_█__▄█_"

  (sparkly-vs '(0 4 0 0 2 7 0) :bar " ░▒▓█")
  => "\
     ▓
 █  ▒█"

  (sparkly-vs '(0 4 0 0 2 7 0) :bar "○◔◑◕●")
  => "\
     ◕
○●○○◑●○"

  ;;;;;; by let-binding sparkly-bars                          (overrides all)
  (let ((sparkly-bars " ▁▂▃▄▅▆▇█"))
    (sparkly-vs '(0 4 0 0 2 7 0)))
  => " ▄  ▂▇"

  (let ((sparkly-bars ".▁▂▃▄▅▆▇█"))
    (sparkly-vs '(0 4 0 0 2 7 0) :bar "_▂▄▆█"))
  => ".▄..▂▇."

  ;;;; Errors
  (sparkly-vs  [5 20] :lns 4 :fac 1) !!> error ; not a list
  (sparkly-vs '(5 20) :lns 4 :fac 1) !!> error ; mutually exclusive
  (sparkly-vs '(5 20) :fit 2)        !!> error ; not a boolean
  (sparkly-vs '(5 20) :lns 0)        !!> error ; ≤ 0
  (sparkly-vs '(5 20) :fac 0)        !!> error
  (sparkly-vs '(5 20) :lim 0)        !!> error
  (sparkly-vs '(5 20) :lns -1)       !!> error
  (sparkly-vs '(5 20) :fac -1)       !!> error
  (sparkly-vs '(5 20) :lim -1)       !!> error)

(exemplify-ert sparkly--parse
  ;;;; Combinations                             lns fac   wrp wsp bar
  (sparkly--parse '(5 20) :fac 1)          => '(20  1.0   nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :fac 0.375)      => '(7.5 0.375 nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :lns 7.5)        => '(7.5 0.375 nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :fac 1 :lim 5)   => '(5   0.25  nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :lns 4)          => '(4   0.2   nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :fac 1 :lim 3)   => '(3   0.15  nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :lns 4 :lim 3)   => '(3   0.15  nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :fit t)          => '(3   0.15  nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :fit nil)        => '(2.5 0.125 nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20))                 => '(2.5 0.125 nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :fac 1 :lim 2.5) => '(2.5 0.125 nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :lim 2)          => '(2   0.1   nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :lns 1)          => '(1   0.05  nil nil "_▁▂▃▄▅▆▇█")

  (sparkly--parse '(5 20) :lns 1 :wrp 100)      => '(1 0.05 100 nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :lns 1 :wrp 8 :wsp 1) => '(1 0.05   8   1 "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(5 20) :lns 1 :bar "_▂▄▆█")  => '(1 0.05 nil nil "_▂▄▆█")

  ;;;; All values are zero
  (sparkly--parse '(0 0 0 0) :lns 5) => '(5 0.125 nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(0 0 0 0))        => '(1 0.125 nil nil "_▁▂▃▄▅▆▇█")
  (sparkly--parse '(0 0 0 0) :wrp 2) => '(1 0.125   2 nil "_▁▂▃▄▅▆▇█")

  ;;;; Errors
  (sparkly--parse  [5 20] :lns 4 :fac 1)       !!> error ; not a list
  (sparkly--parse '(5 20) :lns 4 :fac 1)       !!> error ; mutually exclusive
  (sparkly--parse '(5 20) :fit 2)              !!> error ; not a boolean
  (sparkly--parse '(5 20) :lns 0)              !!> error ; ≤ 0
  (sparkly--parse '(5 20) :fac 0)              !!> error
  (sparkly--parse '(5 20) :lim 0)              !!> error
  (sparkly--parse '(5 20) :lns -1)             !!> error
  (sparkly--parse '(5 20) :fac -1)             !!> error
  (sparkly--parse '(5 20) :lim -1)             !!> error)


;;;; Wrapping up

;; Local Variables:
;; coding:                     utf-8
;; indent-tabs-mode:           nil
;; sentence-end-double-space:  nil
;; outline-regexp:             ";;;;* "
;; End:

;;; examples.el ends here
