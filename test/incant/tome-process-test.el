;;; tome-process-test.el --- Bridge tests against a fake helper -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(defconst tome-test--fake
  (expand-file-name "fake-voiced.py" (file-name-directory (or load-file-name buffer-file-name))))

;; The fake helper is no Incant.app, which macOS's daemon must be.
(setq incant-transport 'stdio)

(defun tome-test--phrase (text)
  "A phrase request for TEXT, whose commands incant.el parses itself."
  `((phrase . ((text . ,text) (commands . [])))))

(defun tome-test--state (&rest state)
  `((emit . ((method . "state")
             (params . ((asleep . ,(if (plist-get state :asleep) t :false))
                        (muted . ,(if (plist-get state :muted) t :false))
                        (pushToTalk . :false) (held . :false) (microphone . "")))))))

(defconst tome-test--listening '((wait_for . "setContext")))

(defun tome-test--received (file)
  "The messages the fake helper replaying FILE got, oldest first."
  (with-temp-buffer
    (when (file-exists-p (concat file ".received"))
      (insert-file-contents (concat file ".received")))
    (mapcar (lambda (l) (json-parse-string l :object-type 'alist :null-object nil :false-object nil))
            (split-string (buffer-string) "\n" t))))

(defmacro tome-test-with-helper (scenario &rest body)
  "Run BODY with the fake helper replaying SCENARIO in a pinned test buffer.
Inside BODY, (sent METHOD) returns the params of each message METHOD the
helper got, and `received' all of them."
  (declare (indent 1))
  `(let* ((file (make-temp-file "tome-scenario" nil ".json"
                                (json-serialize (vconcat ,scenario))))
          (incant-program tome-test--fake)
          (incant-args (list file))
          (received (lambda () (tome-test--received file)))
          (sent (lambda (method)
                  (mapcar (lambda (m) (alist-get 'params m))
                          (seq-filter (lambda (m) (equal (alist-get 'method m) method)) (funcall received))))))
     (ignore sent)
     (unwind-protect
         (tome-test-with-buffer "alpha beta gamma\n" '(("default" ?a 1) ("blue" ?b 7) ("default" ?g 12))
           (add-hook 'incant-state-change-functions #'incant--on-state-change)
           (add-hook 'post-command-hook #'incant--after-command)
           (incant--start)
           ,@body)
       (remove-hook 'incant-state-change-functions #'incant--on-state-change)
       (remove-hook 'post-command-hook #'incant--after-command)
       (incant--stop)
       (delete-file file)
       (ignore-errors (delete-file (concat file ".received"))))))

(defun tome-test--wait (pred &optional seconds)
  (with-timeout ((or seconds 5) (error "Timed out waiting"))
    (while (not (funcall pred))
      (accept-process-output nil 0.02)
      (when unread-command-events (tome-test--command-loop)))))

(define-minor-mode tome-test-warm-mode "For tests.")

(defun tome-test--settle () (dotimes (_ 10) (accept-process-output nil 0.02)))

(defun tome-test--contexts (sent)
  "The vocabularies the helper was told to listen with, by SENT."
  (mapcar (lambda (p) (aref (alist-get 'grammars p) 0)) (funcall sent "setContext")))

(defun tome-test--fields (sent method field)
  "The values of FIELD in the METHOD messages, by SENT, that hold it."
  (mapcar (lambda (p) (alist-get field p))
          (seq-filter (lambda (p) (assq field p)) (funcall sent method))))

(defun tome-test--answers (received)
  "The client's answers in RECEIVED, each (ID RESULT ERROR-MESSAGE)."
  (mapcar (lambda (m) (list (alist-get 'id m) (alist-get 'result m) (alist-get 'message (alist-get 'error m))))
          (seq-remove (lambda (m) (alist-get 'method m)) (funcall received))))

(defun tome-test-refuses () (interactive) (user-error "Nothing to refuse"))

(ert-deftest tome-bridge-listens-for-emacs-command-names ()
  (tome-test-with-helper (list tome-test--listening)
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (let* ((grammar (alist-get 'grammar (car (funcall sent "setGrammar"))))
           (names (alist-get 'emacs (alist-get 'lists grammar))))
      (should (seq-some (lambda (tm) (equal (alist-get 'text tm) "{run} <emacs>")) (alist-get 'templates grammar)))
      (should (seq-contains-p names "save buffer"))
      (should-not (seq-contains-p names "tome test internal")))))

(defvar tome-test-warm-mode-map (make-sparse-keymap))
(defun tome-test-warm-hello () (interactive))
(defun tome-test-warm-later () (interactive))

(ert-deftest tome-bridge-builds-ahead-a-family-but-reads-its-keymap-when-its-mode-is-on ()
  (tome-test-with-helper (list tome-test--listening)
    (tome-test--wait (lambda () incant--listening))
    (define-key tome-test-warm-mode-map "a" #'tome-test-warm-hello)
    (unwind-protect
        (progn
          (tome-define-family "warming" 'tome-test-warm-mode "tome-test-warm-")
          (let ((incant-warm-count 100)) (incant--warm))
          (tome-test--wait
           (lambda ()
             (seq-some (lambda (p)
                         (seq-contains-p (alist-get 'customcommand (alist-get 'lists (alist-get 'grammar p)))
                                         "warming hello"))
                       (funcall sent "setGrammar"))))
          (define-key tome-test-warm-mode-map "b" #'tome-test-warm-later)
          (with-temp-buffer
            (set-window-buffer nil (current-buffer))
            (tome-test-warm-mode 1)
            (incant--update-slots)
            (should (tome-test-parse "warming later" 'awake))))
      (setq tome-test-warm-mode-map (make-sparse-keymap))
      (tome-define-family "warming" 'tome-test-warm-mode "tome-test-warm-")
      (setq tome--families (assq-delete-all 'tome-test-warm-mode tome--families)))))

(defun tome-test--level (&rest problems)
  "A startup report, or with a first argument of `check' a requested one."
  `((emit . ((method . "audioLevel")
             (params . ((requested . ,(if (eq (car problems) 'check) (progn (pop problems) t) :false))
                        (peakDb . -3.0) (speechDb . -20.5) (noiseDb . -61.0) (clipped . 0.0)
                        (problems . ,(vconcat problems))))))))

(defmacro tome-test-messages (&rest body)
  "Run BODY, then return the messages it showed, oldest first."
  `(let ((messages nil))
     (cl-letf (((symbol-function 'message)
                (lambda (fmt &rest args) (when fmt (push (apply #'format fmt args) messages)))))
       ,@body)
     (nreverse messages)))

;;;; macOS microphone permission

(defmacro tome-test-with-macos-app (plist &rest body)
  "Run BODY as GUI Emacs on macOS from an Emacs.app whose Info.plist is PLIST."
  (declare (indent 1))
  `(let* ((app (make-temp-file "incant-app" t))
          (macos (expand-file-name "Emacs.app/Contents/MacOS/" app))
          (system-type 'darwin)
          (incant-transport 'stdio)
          (initial-window-system 'ns)
          (invocation-directory macos))
     (unwind-protect
         (progn
           (make-directory macos t)
           (with-temp-file (expand-file-name "../Info.plist" macos) (insert ,plist))
           ,@body)
       (delete-directory app t))))

(defconst tome-test--plist-without-mic
  "<plist><dict><key>CFBundleIdentifier</key><string>org.gnu.Emacs</string></dict></plist>")

(defconst tome-test--plist-with-mic
  "<plist><dict><key>NSMicrophoneUsageDescription</key><string>Voice editing</string></dict></plist>")

(defmacro tome-test-with-fake-app (&rest body)
  "Run BODY with the fake helper inside an Incant.app, as macOS's daemon must be."
  (declare (indent 0))
  `(let* ((dir (make-temp-file "incant" t))
          (fake tome-test--fake)
          (tome-test--fake (expand-file-name "Incant.app/Contents/MacOS/incant" dir)))
     (unwind-protect
         (progn
           (make-directory (file-name-directory tome-test--fake) t)
           (copy-file fake tome-test--fake)
           ,@body)
       (delete-directory dir t))))

(defun tome-test--messages-when-killed (signal)
  "Messages shown when the fake helper kills itself with SIGNAL."
  (let ((messages nil))
    (cl-letf (((symbol-function 'message)
               (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
      (tome-test-with-helper (list tome-test--listening `((signal . ,signal)))
        (tome-test--wait (lambda () (not (incant-running-p))))
        (tome-test--settle)))
    messages))

(ert-deftest tome-bridge-names-hats-as-they-were-at-its-first-phrase-of-an-utterance ()
  ;; "take air then focus browser then chuck blue bomb": the middle
  ;; command is another client's, and the blue hat moves meanwhile.
  (tome-test-with-helper (list tome-test--listening
                                  '((phrase . ((text . "take air") (commands . []) (chain . 5) (place . 0) (runs . 3))))
                                  '((wait_for . :null))
                                  '((sleep . 0.5))
                                  '((phrase . ((text . "chuck blue bomb") (commands . []) (chain . 5) (place . 2) (runs . 3)))))
    (save-excursion (goto-char (point-max)) (insert "bravo\n"))
    (tome-test--wait (lambda () (tome-test--answers received)))
    (setq tome-hats-test-map '(("default" ?a 1) ("blue" ?b 18) ("default" ?g 12)))
    (tome-test--wait (lambda () (= 2 (length (tome-test--answers received)))))
    (should (equal (buffer-string) "alpha gamma\nbravo\n"))))

(ert-deftest tome-bridge-names-hats-as-they-were-in-a-later-chain-of-an-utterance ()
  ;; "take air then focus browser then chuck blue bomb then chuck air":
  ;; incant.el's second phrase is a chain of its own.
  (tome-test-with-helper (list tome-test--listening
                                  '((phrase . ((text . "take air") (commands . []) (chain . 5) (place . 0) (runs . 3))))
                                  '((wait_for . :null))
                                  '((sleep . 0.5))
                                  '((phrase . ((text . "chuck blue bomb then chuck air") (commands . [])
                                               (chain . 5) (place . 2) (runs . 3)))))
    (save-excursion (goto-char (point-max)) (insert "bravo\n"))
    (tome-test--wait (lambda () (tome-test--answers received)))
    (setq tome-hats-test-map '(("default" ?a 1) ("blue" ?b 18) ("default" ?g 12)))
    (tome-test--wait (lambda () (= 2 (length (tome-test--answers received)))))
    (should (equal (buffer-string) "gamma\nbravo\n"))))

(ert-deftest tome-bridge-keeps-an-utterances-hats-while-the-next-arrives ()
  ;; Utterance 5's last phrase waits to run when utterance 6, also
  ;; several clients', comes.
  (tome-test-with-helper (list tome-test--listening
                                  '((phrase . ((text . "take air") (commands . []) (chain . 5) (place . 0) (runs . 3))))
                                  '((wait_for . :null))
                                  '((sleep . 0.5))
                                  '((phrase . ((text . "chuck blue bomb") (commands . []) (chain . 5) (place . 2) (runs . 3))))
                                  '((phrase . ((text . "take gust") (commands . []) (chain . 6) (place . 0) (runs . 2)))))
    (save-excursion (goto-char (point-max)) (insert "bravo\n"))
    (tome-test--wait (lambda () (tome-test--answers received)))
    (setq tome-hats-test-map '(("default" ?a 1) ("blue" ?b 18) ("default" ?g 12)))
    (tome-test--wait (lambda () (= 3 (length (tome-test--answers received)))))
    (should (equal (buffer-string) "alpha gamma\nbravo\n"))))

(ert-deftest tome-bridge-answers-run-once-the-command-it-read-ran ()
  ;; Speech after "run emacs lisp mode" is heard with the code words.
  (tome-test-with-helper (list tome-test--listening (tome-test--phrase "run emacs lisp mode"))
    (with-timeout (5 (error "Timed out waiting"))
      (while (not unread-command-events) (accept-process-output nil 0.02)))
    (tome-test--command-loop "go ahead")
    (tome-test--wait (lambda () (tome-test--answers received)))
    (let* ((all (funcall received))
           (answer (seq-position all (seq-find (lambda (m) (not (alist-get 'method m))) all)))
           (code (seq-position all (seq-find (lambda (m) (and (equal (alist-get 'method m) "setContext")
                                                               (equal (alist-get 'grammars (alist-get 'params m))
                                                                      ["code"])))
                                             all))))
      (should (eq major-mode 'emacs-lisp-mode))
      (should code)
      (should (< code answer)))))

(ert-deftest tome-bridge-quitting-emacs-removes-hats-then-shuts-the-helper-down ()
  (let ((incant-transport 'stdio))
    (tome-test-with-helper (list tome-test--listening)
      (tome-test--wait (lambda () (eq (incant-status) 'awake)))
      (incant-mode 1)
      (let (hats-at-shutdown)
        (cl-letf* ((request (symbol-function 'jsonrpc-async-request))
                   ((symbol-function 'jsonrpc-async-request)
                    (lambda (conn method &rest args)
                      (when (equal method "shutdown")
                        (setq hats-at-shutdown (list global-hatty-mode)))
                      (apply request conn method args))))
          (unwind-protect (run-hooks 'kill-emacs-hook)
            (incant-mode -1)))
        (should (equal hats-at-shutdown '(nil))))
      (should (eq (incant-status) 'off))
      (should (equal (alist-get 'method (car (last (funcall received)))) "shutdown")))))

(ert-deftest tome-record-session-keeps-the-running-mode ()
  (let* ((incant-record-directory (make-temp-file "tome-rec" t))
         (file (make-temp-file "tome-scenario" nil ".json" "[]"))
         (incant-program tome-test--fake)
         (incant-args (list file))
         (shapes hatty-shapes))
    (unwind-protect
        (tome-test-with-buffer "alpha beta\n" nil
          (incant-mode 1)
          (incant-record-session)
          (incant-record-session)
          (incant-mode -1)
          (should (equal hatty-shapes shapes)))
      (incant-mode -1)
      (setq hatty-shapes shapes)
      (delete-directory incant-record-directory t))))

;;;; Log

(defun tome-test--log ()
  (with-current-buffer (get-buffer-create "*incant-log*") (buffer-string)))

(defmacro tome-test-with-fresh-log (&rest body)
  `(progn (when (get-buffer "*incant-log*") (kill-buffer "*incant-log*"))
          ,@body))

(ert-deftest tome-loading-changes-nothing-until-the-mode-is-on ()
  (let* ((check "(progn (require 'incant-mode) (require 'tome) (setq incant-command-set 'tome)
                         (prin1 (list (key-binding [incant-say]) (memq #'incant--before-exit kill-emacs-hook)
                                      (memq #'tome-commands--after-load after-load-functions)
                                      (memq #'incant-voice-command mc--default-cmds-to-run-once)
                                      phony-mode phony-recognition-engine (not (eq phony-ast-evaluation-function #'phony-generate-event))
                                      (incant-compat-module-enabled-p 'tome)))
                         (incant-mode 1)
                         (prin1 (and (key-binding [incant-say]) (memq #'tome-say-chuck mc--default-cmds-to-run-once) t))
                         (incant-mode -1)
                         (prin1 (list (key-binding [incant-say]) (memq #'incant--before-exit kill-emacs-hook)
                                      (memq #'tome-say-chuck mc--default-cmds-to-run-once))))")
         (out (with-output-to-string
                (apply #'call-process (expand-file-name invocation-name invocation-directory) nil standard-output nil
                       "-Q" "-batch" (append (mapcan (lambda (dir) (list "-L" dir)) load-path)
                                             (list "--eval" check))))))
    (should (string-suffix-p "(nil nil nil nil nil nil nil nil)t(nil nil nil)" (string-trim out)))))

(ert-deftest tome-every-file-of-tome-loads-on-its-own ()
  (dolist (file (directory-files (file-name-directory (locate-library "tome")) nil "\\`[a-z].*\\.el\\'"))
    (let ((status (apply #'call-process (expand-file-name invocation-name invocation-directory) nil nil nil
                         "-Q" "-batch" (append (mapcan (lambda (dir) (list "-L" dir)) load-path)
                                               (list "-l" (file-name-sans-extension file))))))
      (should (equal (cons file status) (cons file 0))))))
