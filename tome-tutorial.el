;;; tome-tutorial.el --- Interactive Tome tutorial -*- lexical-binding: t -*-

;; SPDX-License-Identifier: AGPL-3.0-or-later

;;; Code:

(require 'tome-act)

(defconst tome-tutorial--buffer "*tome tutorial*")

(defconst tome-tutorial--dir
  (file-name-directory (or load-file-name buffer-file-name)))

(defun tome-tutorial--open (file name mode)
  "Show a fresh copy of FILE in buffer NAME with major MODE and return it.
Draws hats, so the copy has hats a command can name, and refuses when
`tome-hats' is off."
  (unless tome-hats
    (user-error "The tutorial names hats; turn on `tome-hats' first"))
  (unless tome-hats--saved
    (tome-hats-enable))
  (let ((buffer (get-buffer-create name)))
    (with-current-buffer buffer
      (let ((inhibit-read-only t))
        (erase-buffer)
        (insert-file-contents (expand-file-name file tome-tutorial--dir)))
      (funcall mode)
      (set-buffer-modified-p nil)
      (goto-char (point-min)))
    buffer))

(defun tome-tutorial ()
  "Start the Tome tutorial in a private buffer, with hats shown."
  (interactive)
  (switch-to-buffer (tome-tutorial--open "tome-tutorial.txt" tome-tutorial--buffer #'text-mode))
  (unless tome-engine-started
    (message "Start your voice front end to say the tutorial's commands")))

(defvar tome-tutorial--step nil
  "The heading of the tutorial step shown last, for `tome-tutorial-resume'.")

(defun tome-tutorial--show-step ()
  "Show the step at point from its heading, and remember it."
  (beginning-of-line)
  (setq tome-tutorial--step (buffer-substring-no-properties (point) (line-end-position)))
  (when-let* ((window (get-buffer-window)))
    (set-window-start window (point))))

(defun tome-tutorial-next ()
  "Go to the tutorial's next step."
  (interactive)
  (end-of-line)
  (unless (re-search-forward "^\\* " nil t) (user-error "this is the last step"))
  (tome-tutorial--show-step))

(defun tome-tutorial-previous ()
  "Go to the tutorial's previous step."
  (interactive)
  (beginning-of-line)
  (unless (re-search-backward "^\\* " nil t) (user-error "this is the first step"))
  (tome-tutorial--show-step))

(defun tome-tutorial-restart ()
  "Start the tutorial again from a fresh copy."
  (interactive)
  (setq tome-tutorial--step nil)
  (tome-tutorial))

(defun tome-tutorial-resume ()
  "Go back to the tutorial, at the step shown last."
  (interactive)
  (if-let* ((buffer (get-buffer tome-tutorial--buffer)))
      (switch-to-buffer buffer)
    (let ((step tome-tutorial--step))
      (tome-tutorial)
      (when (and step (search-forward (concat "\n" step "\n") nil t))
        (forward-line -1)
        (tome-tutorial--show-step)))))

(defun tome-tutorial--headings ()
  "The tutorial's step headings, from its buffer or its file."
  (with-current-buffer (or (get-buffer tome-tutorial--buffer)
                           (let ((b (generate-new-buffer " *tome tutorial steps*" t)))
                             (with-current-buffer b
                               (insert-file-contents (expand-file-name "tome-tutorial.txt" tome-tutorial--dir)))
                             b))
    (prog1 (save-excursion
             (goto-char (point-min))
             (let (headings)
               (while (re-search-forward "^\\* \\(.*\\)" nil t)
                 (push (match-string-no-properties 1) headings))
               (nreverse headings)))
      (unless (equal (buffer-name) tome-tutorial--buffer) (kill-buffer)))))

(defun tome-tutorial-list ()
  "List the tutorial's steps, each with the number \"tutorial <n>\" takes."
  (interactive)
  (with-help-window "*tome tutorial steps*"
    (seq-do-indexed (lambda (heading i) (princ (format "%3d  %s\n" (1+ i) (capitalize heading))))
                    (tome-tutorial--headings))))

(defun tome-tutorial-step (n)
  "Go to the tutorial's step N, opening the tutorial if it is not open."
  (interactive "p")
  (unless (<= 1 n (length (tome-tutorial--headings)))
    (user-error "The tutorial has no step %d" n))
  (if-let* ((buffer (get-buffer tome-tutorial--buffer)))
      (switch-to-buffer buffer)
    (tome-tutorial))
  (goto-char (point-min))
  (re-search-forward "^\\* " nil t n)
  (tome-tutorial--show-step))

(defun tome-tutorial--shown-p ()
  (equal (buffer-name) tome-tutorial--buffer))

(defun tome-tutorial-code ()
  "Open the tutorial's code practice in another window."
  (interactive)
  (pop-to-buffer
   (tome-tutorial--open "tome-tutorial.py" "*tome tutorial code*"
                           (if (and (fboundp 'treesit-language-available-p)
                                    (treesit-language-available-p 'python))
                               #'python-ts-mode
                             #'python-mode))))

(tome-define-commands
 'tutorial '(("tutorial next" tome-tutorial-next)
             ("tutorial previous" tome-tutorial-previous)
             ("tutorial restart" tome-tutorial-restart))
 :when (lambda () (tome-tutorial--shown-p)))

(provide 'tome-tutorial)
;;; tome-tutorial.el ends here
