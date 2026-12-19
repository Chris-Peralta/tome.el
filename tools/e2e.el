;;; e2e.el --- Drive the real helper and Emacs through one session clip -*- lexical-binding: t -*-

;; Environment: INCANT_PROGRAM (the helper), INCANT_SESSION (rendered
;; session JSON), INCANT_INPUT (file or mic), INCANT_HELPER_ARGS (extra
;; helper arguments), and for mic input INCANT_SINK (the null sink to
;; play into).
;; With TOME_LEYLINE naming a leyline checkout, Tome runs with leyline,
;; configured by the snippet Tome's README gives.
;; Prints one JSON result line and exits 0 on success.

(require 'incant-mode)
(require 'tome)
(setq incant-command-set 'tome)

(defun e2e--readme-leyline ()
  "The Elisp of the README's leyline section, but its install line."
  (with-temp-buffer
    (insert-file-contents (expand-file-name "../README.md" (file-name-directory load-file-name)))
    (re-search-forward "^### leyline")
    (re-search-forward "^```elisp\n")
    (let ((start (point)))
      (re-search-forward "^```")
      (car (read-from-string
            (concat "(progn "
                    (replace-regexp-in-string "^(use-package.*$" ""
                                              (buffer-substring start (match-beginning 0)))
                    ")"))))))

(when-let* ((leyline (getenv "TOME_LEYLINE")))
  (add-to-list 'load-path leyline)
  (require 'leyline)
  (eval (e2e--readme-leyline) t))

(defun e2e--env (name) (or (getenv name) (error "%s not set" name)))

(defun e2e--end () "End `e2e--wait'." (interactive))
(define-key global-map [e2e-end] #'e2e--end)
(add-to-list 'mc--default-cmds-to-run-once 'e2e--end)

(defun e2e--wait ()
  "Wait for the helper, then let the command loop run queued events, as
an idle interactive Emacs would."
  (accept-process-output nil 0.05)
  (when unread-command-events (execute-kbd-macro [e2e-end])))

(let* ((session-file (e2e--env "INCANT_SESSION"))
       (session (json-parse-string (with-temp-buffer (insert-file-contents session-file) (buffer-string))
                                   :object-type 'alist :array-type 'list))
       (input (e2e--env "INCANT_INPUT"))
       (audio (expand-file-name (alist-get 'audio session) (file-name-directory session-file)))
       (fixture (with-temp-buffer
                  (insert-file-contents (expand-file-name "../testdata/sessions/fixture.txt" (file-name-directory load-file-name)))
                  (buffer-string)))
       (expect (alist-get 'expect session))
       (states (list "awake"))
       (finished nil)
       (buf (get-buffer-create "session")))
  (when-let* ((setup (alist-get 'setup session)))
    (eval (car (read-from-string (concat "(progn " setup ")"))) t))
  (switch-to-buffer buf)
  (text-mode)
  (buffer-disable-undo)
  (insert fixture)
  (buffer-enable-undo)
  (goto-char (if (equal (alist-get 'point session) "start") (point-min) (point-max)))
  (setq tome-hats-test-map
        (mapcar (pcase-lambda (`(,color ,char (,line ,col))) (list color (string-to-char char) (cons line col)))
                (alist-get 'hats session)))
  ;; A file and the test's own microphone are one run's, never a shared daemon's.
  (setq incant-transport 'stdio
        incant-program (e2e--env "INCANT_PROGRAM"))
  (setq incant-args
        (append (split-string (or (getenv "INCANT_HELPER_ARGS") ""))
                (when (equal input "file") (list "-input" audio "-realtime"))))
  (add-hook 'incant-state-change-functions
            (lambda (s) (push (symbol-name (if (and (eq s 'awake) (not (eq incant-speech-mode 'command)))
                                               incant-speech-mode
                                             s))
                              states)))
  (add-hook 'incant-event-functions
            (lambda (m) (when (equal (alist-get 'code (alist-get 'params m)) "input_finished") (setq finished t))))
  (let ((process-environment (if (equal input "mic")
                                 (cons (concat "PULSE_SOURCE=" (e2e--env "INCANT_SINK") ".monitor") process-environment)
                               process-environment)))
    (incant-on))
  (with-timeout (60 (error "Helper did not start"))
    (while (not (eq (incant-status) 'awake)) (e2e--wait)))
  (if (equal input "file")
      (with-timeout (120 (error "Clip did not finish"))
        (while (not finished) (e2e--wait)))
    (let ((player (start-process "paplay" nil "paplay" (concat "--device=" (e2e--env "INCANT_SINK")) audio)))
      (with-timeout (120 (error "Playback did not finish"))
        (while (process-live-p player) (e2e--wait)))))
  ;; Let trailing commands finish endpointing and flashing.
  (let ((until (+ (float-time) 2.5)))
    (while (< (float-time) until) (e2e--wait)))
  (incant-off)
  (let* ((text (buffer-string))
         (states (nreverse states))
         (undo-ok (progn
                    (undo-start)
                    (while (and pending-undo-list (not (equal (buffer-string) fixture)))
                      (undo-more 1))
                    (equal (buffer-string) fixture)))
         (ok (and (equal text (alist-get 'text expect))
                  (equal states (alist-get 'states expect))
                  undo-ok)))
    (princ (json-serialize `((session . ,(file-name-base session-file)) (input . ,input) (ok . ,(if ok t :false))
                             (text . ,text) (states . ,(vconcat states)) (undo_restores_fixture . ,(if undo-ok t :false)))))
    (terpri)
    (unless ok
      (with-current-buffer "*incant-log*" (message "%s" (buffer-string))))
    (kill-emacs (if ok 0 1))))
