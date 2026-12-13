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

(ert-deftest tome-bridge-starts-awake-and-answers-phrases-once-they-ran ()
  (tome-test-with-helper (list tome-test--listening (tome-test--phrase "chuck blue bomb")
                                  (tome-test--phrase "chuck blue air"))
    (tome-test--wait (lambda () (= 2 (length (tome-test--answers received)))))
    (should (equal (buffer-string) "alpha gamma\n"))
    (should (eq (incant-status) 'awake))
    (let ((init (car (funcall sent "initialize"))))
      (should (equal (alist-get 'protocolVersion init) incant-protocol-version)))
    (should (equal (alist-get 'name (car (funcall sent "setGrammar"))) "awake"))
    (should (equal (tome-test--contexts sent) '("awake")))
    (pcase-let ((`((,_ nil ,ran) (,_ nil ,refusal))
                 (sort (tome-test--answers received) :key #'car)))
      (should-not ran)
      (should (string-match-p "air" refusal)))))

;; Errors when run, from the command loop.
(defun tome-test-refuses () (interactive) (user-error "Nothing to refuse"))

(ert-deftest tome-bridge-answers-a-command-run-from-the-command-loop-once-it-ran ()
  (unwind-protect
      (progn
        (incant-define-commands 'tome-test '(("refuse now" tome-test-refuses) ("stay put" ignore)))
        (tome-test-with-helper (list tome-test--listening (tome-test--phrase "refuse now")
                                        (tome-test--phrase "stay put"))
          ;; The command loop reports the error, as Emacs's would.
          (while (condition-case nil
                     (progn (tome-test--wait (lambda () (= 2 (length (tome-test--answers received))))) nil)
                   (user-error t)))
          (pcase-let ((`((,_ nil ,refusal) (,_ nil ,ran))
                       (sort (tome-test--answers received) :key #'car)))
            (should (equal refusal "Nothing to refuse"))
            (should-not ran))))
    (incant-define-commands 'tome-test nil)))

(ert-deftest tome-bridge-drops-phrases-heard-before-it-listened-otherwise ()
  (tome-test-with-helper (list tome-test--listening '((wait_for . "set:asleep"))
                                  `((phrase . ((text . "chuck blue bomb")
                                               (commands . [((words . "chuck blue bomb")
                                                             (command . ((grammar . "awake"))))])))))
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (incant-sleep)
    (tome-test--wait (lambda () (tome-test--answers received)))
    (should (string-match-p "dropped" (nth 2 (car (tome-test--answers received)))))
    (should (equal (buffer-string) "alpha beta gamma\n"))))

(ert-deftest tome-bridge-listens-for-emacs-command-names ()
  (tome-test-with-helper (list tome-test--listening)
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (let* ((grammar (alist-get 'grammar (car (funcall sent "setGrammar"))))
           (names (alist-get 'emacs (alist-get 'lists grammar))))
      (should (seq-some (lambda (tm) (equal (alist-get 'text tm) "{run} <emacs>")) (alist-get 'templates grammar)))
      (should (seq-contains-p names "save buffer"))
      (should-not (seq-contains-p names "tome test internal")))))

(ert-deftest tome-bridge-sends-changed-runtime-slots-alone ()
  (tome-test-with-helper (list tome-test--listening)
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    ;; Whatever earlier tests changed goes first.
    (incant--send-vocabulary)
    (tome-test--settle)
    (let ((grammars (length (funcall sent "setGrammar")))
          (lists (length (tome-test--fields sent "updateGrammar" 'lists))))
      (unwind-protect
          (progn
            (incant-define-commands 'tome-test-slot-commands '(("shout here" ignore)))
            (incant--send-vocabulary)
            (tome-test--wait (lambda () (> (length (tome-test--fields sent "updateGrammar" 'lists)) lists)))
            (let ((change (car (last (seq-filter (lambda (p) (assq 'lists p)) (funcall sent "updateGrammar"))))))
              (should (equal (alist-get 'name change) "awake"))
              (should (equal (mapcar #'car (alist-get 'lists change)) '(customcommand)))
              (should (seq-contains-p (alist-get 'customcommand (alist-get 'lists change)) "shout here")))
            (let ((incant-grammar-change-hook nil))
              (incant-define-commands 'tome-test-slot-commands '(("whisper here" ignore)))
              (tome-define-actions 'tome-test-slot-actions '(("spread" upcase-region))))
            (incant--send-vocabulary)
            (tome-test--wait (lambda () (> (length (tome-test--fields sent "updateGrammar" 'lists)) (1+ lists))))
            (let ((change (car (last (tome-test--fields sent "updateGrammar" 'lists)))))
              (should (= 2 (length change))))
            (should (= grammars (length (funcall sent "setGrammar")))))
        (incant-define-commands 'tome-test-slot-commands nil)
        (tome-define-actions 'tome-test-slot-actions nil)))))

(ert-deftest tome-bridge-sends-the-whole-grammar-after-a-refused-change ()
  (tome-test-with-helper (list '((refuse . ((updateGrammar:lists . "cannot build")))) tome-test--listening)
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (incant--send-vocabulary)
    (tome-test--settle)
    (let ((grammars (length (funcall sent "setGrammar")))
          (lists (length (tome-test--fields sent "updateGrammar" 'lists))))
      (unwind-protect
          (progn
            (incant-define-commands 'tome-test-slot-commands '(("shout here" ignore)))
            (incant--send-vocabulary)
            (tome-test--wait (lambda () (> (length (tome-test--fields sent "updateGrammar" 'lists)) lists)))
            (tome-test--settle)
            ;; Refused again if sent again: nothing goes until it changes.
            (incant--send-vocabulary)
            (tome-test--settle)
            (should (= (1+ lists) (length (tome-test--fields sent "updateGrammar" 'lists))))
            (should (= grammars (length (funcall sent "setGrammar"))))
            (incant-define-commands 'tome-test-slot-commands '(("whisper here" ignore)))
            (incant--send-vocabulary)
            (tome-test--wait (lambda () (> (length (funcall sent "setGrammar")) grammars)))
            (should (= (1+ lists) (length (tome-test--fields sent "updateGrammar" 'lists)))))
        (incant-define-commands 'tome-test-slot-commands nil)))))

(ert-deftest tome-bridge-sends-again-a-change-taken-back ()
  (tome-test-with-helper (list '((refuse_once . ((setGrammar . -32003)))) tome-test--listening)
    (tome-test--wait (lambda () (>= (length (funcall sent "setGrammar")) 2)))))

(ert-deftest tome-bridge-builds-ahead-the-words-of-a-mode-that-is-off ()
  (tome-test-with-helper (list tome-test--listening)
    (tome-test--wait (lambda () incant--listening))
    (unwind-protect
        (progn
          (incant-define-commands 'tome-test '(("shout here" ignore)) :when 'tome-test-warm-mode)
          (incant--warm)
          (tome-test--wait (lambda () (funcall sent "warmContext")))
          (let* ((warmed (aref (aref (alist-get 'contexts (car (funcall sent "warmContext"))) 0) 0))
                 (grammar (seq-find (lambda (p) (equal (alist-get 'name p) warmed)) (funcall sent "setGrammar"))))
            (should (seq-contains-p (alist-get 'customcommand (alist-get 'lists (alist-get 'grammar grammar)))
                                    "shout here")))
          (should (equal (tome-test--contexts sent) '("awake")))
          (should-not (member "shout here" (cdr (assoc "customcommand" incant-grammar--runtime-slots)))))
      (incant-define-commands 'tome-test nil))))

(ert-deftest tome-bridge-builds-ahead-the-other-speech-modes ()
  (tome-test-with-helper (list '((initialize . ((capabilities . ((recognizer . "fake") (dictation . t))))))
                                  tome-test--listening)
    (tome-test--wait (lambda () incant--listening))
    (let ((incant--speech-modes-used nil))
      (incant--warm)
      (should-not (seq-some (lambda (p) (member (alist-get 'name p) '("dictation" "mixed")))
                            (funcall sent "setGrammar")))
      (unwind-protect
          (progn
            (incant-set-speech-mode 'mixed)
            (incant-set-speech-mode 'command)
            (tome-test--settle)
            (incant--warm)
            (tome-test--wait (lambda () (funcall sent "warmContext")))
            (should (member ["dictation"] (append (alist-get 'contexts (car (last (funcall sent "warmContext")))) nil)))
            (let ((grammars (length (funcall sent "setGrammar"))))
              (incant-set-speech-mode 'dictation)
              (tome-test--wait (lambda () (member "dictation" (tome-test--contexts sent))))
              (should (= grammars (length (funcall sent "setGrammar"))))))
        (incant-set-speech-mode 'command)))))

(defvar tome-test-warm-mode-map (make-sparse-keymap))
(defun tome-test-warm-hello () (interactive))
(defun tome-test-warm-later () (interactive))

(ert-deftest tome-bridge-builds-ahead-a-family-but-reads-its-keymap-when-its-mode-is-on ()
  (tome-test-with-helper (list tome-test--listening)
    (tome-test--wait (lambda () incant--listening))
    (define-key tome-test-warm-mode-map "a" #'tome-test-warm-hello)
    (unwind-protect
        (progn
          (incant-define-family "warming" 'tome-test-warm-mode "tome-test-warm-")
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
            (should (incant-parse "warming later" 'awake))))
      (setq tome-test-warm-mode-map (make-sparse-keymap))
      (incant-define-family "warming" 'tome-test-warm-mode "tome-test-warm-")
      (setq incant--families (assq-delete-all 'tome-test-warm-mode incant--families)))))

(ert-deftest tome-bridge-stops-a-helper-that-refuses-its-versions ()
  (tome-test-with-helper '(((initialize_error . "this engine speaks protocol 4")))
    (let ((messages (tome-test-messages
                     (tome-test--wait (lambda () (not (incant-running-p)))))))
      (should (seq-find (lambda (m) (string-search "protocol 4" m)) messages)))
    (should (eq (incant-status) 'off))
    (should-not (funcall sent "setGrammar"))))

(ert-deftest tome-bridge-follows-the-helpers-sleep ()
  (tome-test-with-helper (list tome-test--listening (tome-test--state :asleep t)
                                  '((wait_for . "set:asleep")) (tome-test--state))
    (tome-test--wait (lambda () (eq (incant-status) 'asleep)))
    ;; The helper hears asleep with its own grammar.
    (should (equal (tome-test--contexts sent) '("awake")))
    (should-not (tome-test--fields sent "set" 'asleep))
    (incant-wake)
    (tome-test--wait (lambda () (equal (tome-test--fields sent "set" 'asleep) '(nil))))
    (incant-sleep)
    (tome-test--wait (lambda () (equal (tome-test--fields sent "set" 'asleep) '(nil t))))))

(ert-deftest tome-bridge-shows-the-microphone-muted ()
  (tome-test-with-helper (list tome-test--listening '((wait_for . "set:muted"))
                                  (tome-test--state :muted t))
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (incant-toggle-mute)
    (tome-test--wait (lambda () (eq (incant-status) 'muted)))
    (incant-hold)
    (incant-release)
    (tome-test--wait (lambda () (= 2 (length (tome-test--fields sent "set" 'held)))))
    (should (equal (tome-test--fields sent "set" 'held) '(t nil)))))

(ert-deftest tome-select-microphone-asks-the-helper-and-sends-the-choice ()
  (tome-test-with-helper (list '((replies . ((listMicrophones . ((devices . [((id . "USB headset") (name . "USB headset"))
                                                                                  ((id . "Built-in") (name . "Built-in") (default . t))])
                                                                       (chosen . ""))))))
                                  tome-test--listening)
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (let (offered)
      (cl-letf (((symbol-function 'completing-read)
                 (lambda (_prompt names &rest _) (setq offered names) "USB headset")))
        (incant-select-microphone))
      (should (equal offered '("System default" "USB headset" "Built-in"))))
    (tome-test--wait (lambda () (funcall sent "setMicrophone")))
    (should (equal (funcall sent "setMicrophone") '(((id . "USB headset")))))))

(ert-deftest tome-bridge-surfaces-helper-errors ()
  (tome-test-with-helper (list '((emit . ((method . "log")
                                             (params . ((level . "error") (code . "mic_unavailable") (message . "no device")))))))
    (let ((messages nil))
      (cl-letf (((symbol-function 'message)
                 (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
        (tome-test--wait (lambda () (seq-find (lambda (m) (string-match-p "mic_unavailable" m)) messages)))))))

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

(ert-deftest tome-bridge-warns-of-a-poor-microphone-at-startup ()
  (tome-test-with-helper (list tome-test--listening (tome-test--level "clipping" "no_speech"))
    (should (member "incant: microphone: it clips: lower the input volume (M-x incant-check-microphone measures again)"
                    (tome-test-messages
                     (tome-test--wait (lambda () (seq-find (lambda (m) (string-search "clips" m)) messages))))))))

(ert-deftest tome-bridge-says-nothing-of-a-silent-start ()
  (tome-test-with-helper (list tome-test--listening (tome-test--level "no_speech") '((stderr . "done")))
    (should-not (seq-find (lambda (m) (string-search "microphone" m))
                          (tome-test-messages
                           (tome-test--wait (lambda ()
                                                 (with-current-buffer "*incant-log*"
                                                   (string-search "stderr done" (buffer-string))))))))))

(ert-deftest tome-check-microphone-reports-what-the-helper-measured ()
  (tome-test-with-helper (list tome-test--listening
                                  ;; The startup report crosses the request.
                                  '((wait_for . "checkAudio")) (tome-test--level "no_speech")
                                  (tome-test--level 'check))
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (should (member "incant: microphone speech -20.5 dBFS, noise -61.0 dBFS: fine"
                    (tome-test-messages
                     (incant-check-microphone)
                     (tome-test--wait (lambda () (seq-find (lambda (m) (string-search "fine" m)) messages))))))))

(ert-deftest tome-check-microphone-gives-up-without-a-report ()
  (tome-test-with-helper (list tome-test--listening)
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (let ((incant--level-timeout 0.2))
      (tome-test-messages
       (incant-check-microphone)
       (tome-test--wait (lambda () (seq-find (lambda (m) (string-search "too little audio" m)) messages)))))))

(ert-deftest tome-normalize-microphone-reaches-the-helper-and-restarts-it ()
  (let ((incant-normalize-microphone t))
    (tome-test-with-helper (list tome-test--listening)
      (tome-test--wait (lambda () (eq (incant-status) 'awake)))
      (incant-sleep)
      (let ((first (jsonrpc--process incant--connection)))
        (should-not (member "-front-end" (process-command first)))
        (setopt incant-normalize-microphone nil)
        (should-not (process-live-p first))
        (should (equal (cadr (member "-front-end" (process-command (jsonrpc--process incant--connection)))) "none"))
        (should (eq incant-state 'asleep))))))

(ert-deftest tome-bridge-reports-crashes ()
  (tome-test-with-helper (list tome-test--listening '((exit . 3)))
    (let ((messages nil))
      (cl-letf (((symbol-function 'message)
                 (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
        (tome-test--wait (lambda () (not (incant-running-p))))
        (tome-test--settle))
      (should (eq (incant-status) 'off))
      (should (seq-find (lambda (m) (string-match-p "exited unexpectedly" m)) messages)))))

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

(ert-deftest tome-macos-refuses-an-app-without-the-microphone-key ()
  (tome-test-with-macos-app tome-test--plist-without-mic
    (let ((err (should-error (tome-test-with-helper nil nil)
                             :type 'user-error)))
      (should (string-match-p "NSMicrophoneUsageDescription" (cadr err))))
    (should (eq (incant-status) 'off))))

(ert-deftest tome-macos-starts-an-app-with-the-microphone-key ()
  (tome-test-with-macos-app tome-test--plist-with-mic
    (tome-test-with-helper (list tome-test--listening)
      (tome-test--wait (lambda () (eq (incant-status) 'awake))))))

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

(ert-deftest tome-macos-daemon-needs-no-microphone-key-in-emacs ()
  "Incant.app holds the microphone permission, not this Emacs's app."
  (tome-test-with-fake-app
    (tome-test-with-macos-app tome-test--plist-without-mic
      (let ((incant-transport 'daemon))
        (tome-test-with-helper (list tome-test--listening)
          (tome-test--wait (lambda () (eq (incant-status) 'awake)))
          (should (equal (nth 1 (process-command (jsonrpc--process incant--connection))) "connect")))))))

(ert-deftest tome-macos-check-can-be-turned-off ()
  (tome-test-with-macos-app tome-test--plist-without-mic
    (let ((incant-macos-check nil))
      (tome-test-with-helper (list tome-test--listening)
        (tome-test--wait (lambda () (eq (incant-status) 'awake)))))))

(ert-deftest tome-macos-warns-that-the-terminal-gets-the-microphone ()
  (let ((system-type 'darwin)
        (incant-transport 'stdio)
        (initial-window-system nil)
        (messages nil))
    (cl-letf (((symbol-function 'message)
               (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
      (tome-test-with-helper (list tome-test--listening)
        (tome-test--wait (lambda () (eq (incant-status) 'awake)))))
    (should (seq-find (lambda (m) (string-match-p "microphone to your terminal" m)) messages))))

(defun tome-test--messages-when-killed (signal)
  "Messages shown when the fake helper kills itself with SIGNAL."
  (let ((messages nil))
    (cl-letf (((symbol-function 'message)
               (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
      (tome-test-with-helper (list tome-test--listening `((signal . ,signal)))
        (tome-test--wait (lambda () (not (incant-running-p))))
        (tome-test--settle)))
    messages))

(ert-deftest tome-macos-explains-a-helper-killed-for-the-missing-key ()
  (tome-test-with-macos-app tome-test--plist-without-mic
    (let* ((incant-macos-check nil)
           (messages (tome-test--messages-when-killed 6)))
      (should (seq-find (lambda (m) (string-match-p "NSMicrophoneUsageDescription.*incant-log" m)) messages)))))

(ert-deftest tome-macos-reports-other-aborts-as-crashes ()
  (tome-test-with-macos-app tome-test--plist-with-mic
    (let ((messages (tome-test--messages-when-killed 6)))
      (should-not (seq-find (lambda (m) (string-match-p "NSMicrophoneUsageDescription" m)) messages))
      (should (seq-find (lambda (m) (string-match-p "exited unexpectedly" m)) messages)))))

(ert-deftest tome-bridge-off-leaves-the-daemon-running ()
  (tome-test-with-fake-app
    (let ((incant-transport 'daemon))
      (tome-test-with-helper (list tome-test--listening)
        (tome-test--wait (lambda () (eq (incant-status) 'awake)))
        (let ((relay (jsonrpc--process incant--connection)))
          (should (equal (nth 1 (process-command relay)) "connect"))
          (incant--stop)
          (should-not (process-live-p relay)))
        (should (eq (incant-status) 'off))
        (should-not (funcall sent "shutdown"))))))

(ert-deftest tome-bridge-off-shuts-its-own-helper-down ()
  (let ((incant-transport 'stdio))
    (tome-test-with-helper (list tome-test--listening)
      (tome-test--wait (lambda () (eq (incant-status) 'awake)))
      (should (equal (nth 1 (process-command (jsonrpc--process incant--connection))) "stdio"))
      (incant--stop)
      (should (eq (incant-status) 'off))
      (should (equal (alist-get 'method (car (last (funcall received)))) "shutdown")))))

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

(ert-deftest tome-macro-replays-a-later-phrase-with-the-hats-there-now ()
  ;; Recorded from an utterance whose hats incant.el has since forgotten.
  (tome-test-with-buffer "alpha bravo gamma\nbravo\n" '(("blue" ?b 7))
    (let ((recorded (tome-hats-snapshot)))
      (incant-release-snapshot recorded)
      (setq tome-hats-test-map '(("blue" ?b 19)))
      (execute-kbd-macro (vector (list 'incant-say "chuck blue bomb" (list :said nil :snapshot recorded))
                                 'tome-test-end))
      (should (equal (buffer-string) "alpha bravo gamma\n")))))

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

(ert-deftest tome-bridge-switches-the-users-rules-without-a-grammar ()
  (phony-defun tome-test-snake "wiggle gadget" :interactive tome-test-warm-mode (insert "_"))
  (unwind-protect
      (progn
        (incant-grammar-sync-user (incant-compat-grammar))
        (tome-test-with-helper (list tome-test--listening '((wait_for . "updateGrammar:off") (count . 2)))
          (tome-test--wait (lambda () (tome-test--fields sent "updateGrammar" 'off)))
          (should (equal (car (tome-test--fields sent "updateGrammar" 'off)) ["wiggle gadget"]))
          (let ((grammars (funcall sent "setGrammar")))
            (tome-test-warm-mode 1)
            (incant--after-command)
            (tome-test--wait (lambda () (cdr (tome-test--fields sent "updateGrammar" 'off))))
            (should (equal (cadr (tome-test--fields sent "updateGrammar" 'off)) []))
            (should (equal (funcall sent "setGrammar") grammars)))))
    (phony-remove-rule 'tome-test-snake)
    (incant-grammar-set-user-commands nil)))

(ert-deftest tome-bridge-explains-a-rejection-when-asked ()
  (let ((incant-explain-rejections t))
    (tome-test-with-helper (list '((replies . ((parse . ((commands)
                                                           (closest . ((id . "call") (grammar . "awake")
                                                                       (matched . 2) (unfitted . "jones"))))))))
                                    tome-test--listening
                                    '((emit . ((method . "rejected") (params . ((text . "call alice jones now")))))))
      (with-current-buffer (get-buffer-create "*incant-log*") (erase-buffer))
      (tome-test--wait (lambda () (string-search "jones\" did not fit"
                                                    (with-current-buffer "*incant-log*" (buffer-string)))))
      (should (equal (alist-get 'text (car (funcall sent "parse"))) "call alice jones now")))))

(ert-deftest tome-bridge-explains-no-rejection-while-a-password-is-read ()
  (let ((incant-explain-rejections t))
    (tome-test-with-helper (list tome-test--listening)
      (tome-test--wait (lambda () (eq (incant-status) 'awake)))
      (with-current-buffer (get-buffer-create "*incant-log*") (erase-buffer))
      (let ((incant--sensitive t))
        (incant--notification incant--connection "rejected" '((text . "hunter two"))))
      (should-not (string-match-p "hunter" (with-current-buffer "*incant-log*" (buffer-string)))))))

(ert-deftest tome-bridge-reports-its-focus ()
  (tome-test-with-helper (list tome-test--listening '((wait_for . "set:focused")))
    (tome-test--wait (lambda () (tome-test--fields sent "set" 'focused)))
    (should (memq (car (tome-test--fields sent "set" 'focused)) '(t nil)))))

(ert-deftest tome-bridge-takes-focus-back-beside-a-terminal-frame ()
  ;; A terminal frame cannot tell its focus; a graphical one beside it
  ;; has focus, loses it to another program, then gets it back.
  (tome-test-with-helper (list tome-test--listening '((wait_for . "set:focused")))
    (tome-test--wait (lambda () (tome-test--fields sent "set" 'focused)))
    (let ((before (length (tome-test--fields sent "set" 'focused)))
          (graphical nil))
      (cl-letf (((symbol-function 'frame-list) (lambda () '(tty gui)))
                ((symbol-function 'frame-focus-state) (lambda (f) (if (eq f 'tty) 'unknown graphical))))
        (dolist (state '(t nil t))
          (setq graphical state)
          (incant--send-focus)))
      (ignore-errors (tome-test--wait (lambda () (>= (length (tome-test--fields sent "set" 'focused)) (+ before 3))) 1))
      (should (equal (nthcdr before (tome-test--fields sent "set" 'focused))
                     '(t nil t))))))

(ert-deftest tome-bridge-refuses-a-grammar-it-never-sent ()
  (tome-test-with-helper (list tome-test--listening
                                  `((phrase . ((text . "chuck blue bomb")
                                               (commands . [((words . "chuck blue bomb")
                                                             (command . ((grammar . "planted"))))])))))
    (tome-test--wait (lambda () (tome-test--answers received)))
    (should (string-match-p "planted" (nth 2 (car (tome-test--answers received)))))
    (should (equal (buffer-string) "alpha beta gamma
"))
    (should (string-match-p "never sent" (with-current-buffer "*incant-log*" (buffer-string))))))

(ert-deftest tome-bridge-keeps-a-password-out-of-its-log ()
  (tome-test-with-helper (list tome-test--listening '((wait_for . "set:sensitive"))
                                  '((phrase . ((text . "say hunter two") (commands . []))))
                                  '((wait_for . "set:sensitive") (count . 2)))
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (with-current-buffer (get-buffer-create "*incant-log*") (erase-buffer))
    (let ((read-passwd-mode t)) (incant--send-sensitive))
    (tome-test--wait (lambda () (tome-test--answers received)))
    (let ((read-passwd-mode nil)) (incant--send-sensitive))
    (tome-test--wait (lambda () (= 2 (length (tome-test--fields sent "set" 'sensitive)))))
    (should (equal (tome-test--fields sent "set" 'sensitive) '(t nil)))
    (should-not (string-match-p "hunter" (with-current-buffer "*incant-log*" (buffer-string))))))

(ert-deftest tome-bridge-says-when-incant-has-not-approved-it ()
  (let ((messages nil))
    (cl-letf (((symbol-function 'message)
               (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
      (tome-test-with-helper (list '((initialize . ((state . ((approved . :false))))))
                                      tome-test--listening)
        (tome-test--wait (lambda () (seq-find (lambda (m) (string-match-p "incant allow" m)) messages)))))))

(ert-deftest tome-bridge-sends-its-vocabulary-again-once-approved ()
  (tome-test-with-helper (list '((initialize . ((state . ((approved . :false))))))
                                  '((refuse_once . ((setBase . -32603))))
                                  tome-test--listening '((sleep . 0.3))
                                  '((emit . ((method . "state")
                                             (params . ((approved . t) (owner . t)
                                                        (changed . "approval")))))))
    (tome-test--wait (lambda () (= 2 (length (funcall sent "setBase")))))
    (tome-test--wait (lambda () (= 2 (length (funcall sent "setContext")))))))

(ert-deftest tome-bridge-runs-phrases-of-a-grammar-sent-before-a-refusal ()
  (tome-test-with-helper (list '((refuse_once . ((setContext . -32603))))
                                  tome-test--listening '((sleep . 0.2))
                                  `((phrase . ((text . "chuck blue bomb")
                                               (commands . [((words . "chuck blue bomb")
                                                             (command . ((grammar . "awake"))))])))))
    (with-current-buffer (get-buffer-create "*incant-log*") (erase-buffer))
    (tome-test--wait (lambda () (tome-test--answers received)))
    (should-not (string-match-p "sent no grammar" (or (nth 2 (car (tome-test--answers received))) "")))
    (should-not (string-match-p "never sent" (with-current-buffer "*incant-log*" (buffer-string))))))

(ert-deftest tome-bridge-keeps-a-password-out-of-its-log-however-jsonrpc-gives-it ()
  (tome-test-with-helper (list tome-test--listening)
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (with-current-buffer (get-buffer-create "*incant-log*") (erase-buffer))
    (let ((incant--sensitive t))
      (string-match "x\\(y\\)" "xy")
      (jsonrpc-convert-from-endpoint incant--connection
                                     '(:jsonrpc "2.0" :method "partial" :params (:text "say hunter two")))
      (should (equal (match-string 1 "xy") "y")))
    (should-not (string-match-p "hunter" (with-current-buffer "*incant-log*" (buffer-string))))))

(ert-deftest tome-bridge-refuses-the-daemon-where-incant-has-none ()
  (let ((incant-transport 'daemon)
        (system-type 'berkeley-unix))
    (should-error (incant--start) :type 'user-error)
    (should-not (incant-running-p))))

(ert-deftest tome-bridge-says-incant-does-not-run-on-windows ()
  (let ((incant-transport 'stdio)
        (system-type 'windows-nt))
    (should (string-match-p "Windows" (cadr (should-error (incant--start) :type 'user-error))))
    (should-not (incant-running-p))))

(ert-deftest tome-bridge-on-macos-needs-the-incant-inside-the-app ()
  (let* ((dir (make-temp-file "incant" t))
         (incant-program (expand-file-name "incant" dir))
         (incant-transport 'daemon)
         (system-type 'darwin))
    (unwind-protect
        (progn
          (write-region "" nil incant-program)
          (set-file-modes incant-program #o755)
          (should (string-match-p "Incant\\.app"
                                  (cadr (should-error (incant--start) :type 'user-error))))
          (should-not (incant-running-p)))
      (delete-directory dir t))))

(ert-deftest tome-bridge-listens-once-a-late-reply-comes ()
  "As after a first start's model download."
  (let ((jsonrpc-default-request-timeout 0.5))
    (tome-test-with-helper (list '((delay . ((setContext . 1.5)))) tome-test--listening)
      (tome-test--wait (lambda () incant--listening))
      (should incant--listening))))

(ert-deftest tome-bridge-answers-a-ping ()
  (tome-test-with-helper (list tome-test--listening
                                  '((emit . ((id . 99) (method . "ping")))))
    (tome-test--wait (lambda () (seq-find (lambda (m) (equal (alist-get 'id m) 99)) (funcall received))))
    (let ((reply (seq-find (lambda (m) (equal (alist-get 'id m) 99)) (funcall received))))
      (should (alist-get 'result reply))
      (should-not (alist-get 'error reply)))))

(ert-deftest tome-bridge-tells-how-to-take-speech-back ()
  (let ((messages nil))
    (cl-letf (((symbol-function 'message)
               (lambda (fmt &rest args) (push (apply #'format fmt args) messages))))
      (tome-test-with-helper (list tome-test--listening
                                      '((emit . ((method . "state")
                                                 (params . ((approved . t) (owner . :false)
                                                            (changed . ["owner"])))))))
        (tome-test--wait (lambda () (seq-find (lambda (m) (string-match-p "took over" m)) messages)))
        (should (string-match-p "incant-off.*incant-on"
                                (seq-find (lambda (m) (string-match-p "took over" m)) messages)))))))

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

(ert-deftest tome-quitting-emacs-removes-hats-without-the-helper ()
  (cl-letf (((symbol-function 'incant--stop) #'ignore))
    (save-window-excursion
      (tome-tutorial)
      (unwind-protect
          (progn
            (should hatty-mode)
            (run-hooks 'kill-emacs-hook)
            (should-not global-hatty-mode)
            (should-not hatty-mode))
        (incant-mode -1)
        (kill-buffer "*tome tutorial*")))))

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

(ert-deftest tome-record-session-saves-before-after-and-events ()
  (let* ((incant-record-directory (make-temp-file "tome-rec" t))
         (scenario (list '((wait_for . "record")) (tome-test--phrase "chuck blue bomb")))
         (file (make-temp-file "tome-scenario" nil ".json" (json-serialize (vconcat scenario))))
         (incant-program tome-test--fake)
         (incant-args (list file)))
    (unwind-protect
        (tome-test-with-buffer "alpha beta gamma\n" '(("blue" ?b 7))
          (hatty-mode 1)
          (hatty-reallocate)
          (cl-letf (((symbol-function 'incant-mode) #'ignore))
            (incant-record-session)
            (tome-test--wait (lambda () (equal (buffer-string) "alpha gamma\n")))
            (incant-record-session))
          (let ((dir (car (directory-files incant-record-directory t "^[0-9]"))))
            (tome-test--wait (lambda () (= 2 (length (seq-filter (lambda (m) (equal (alist-get 'method m) "record"))
                                                                     (tome-test--received file))))))
            (should (equal (mapcar (lambda (m) (alist-get 'path (alist-get 'params m)))
                                   (seq-filter (lambda (m) (equal (alist-get 'method m) "record"))
                                               (tome-test--received file)))
                           (list (expand-file-name "audio.wav" dir) "")))
            (should (equal (with-temp-buffer (insert-file-contents (expand-file-name "before.txt" dir)) (buffer-string))
                           "alpha beta gamma\n"))
            (should (equal (with-temp-buffer (insert-file-contents (expand-file-name "after.txt" dir)) (buffer-string))
                           "alpha gamma\n"))
            (should (string-match-p "chuck blue bomb"
                                    (with-temp-buffer (insert-file-contents (expand-file-name "events.jsonl" dir)) (buffer-string))))
            (should (length= (with-temp-buffer (insert-file-contents (expand-file-name "hats.json" dir))
                                               (json-parse-buffer))
                             3))))
      (incant--stop)
      (delete-directory incant-record-directory t))))

;;;; Log

(defun tome-test--log ()
  (with-current-buffer (get-buffer-create "*incant-log*") (buffer-string)))

(defmacro tome-test-with-fresh-log (&rest body)
  `(progn (when (get-buffer "*incant-log*") (kill-buffer "*incant-log*"))
          ,@body))

(ert-deftest tome-log-summarizes-grammars ()
  (tome-test-with-fresh-log
   (tome-test-with-helper (list tome-test--listening)
     (tome-test--wait (lambda () (eq (incant-status) 'awake)))
     (let ((line (seq-find (lambda (l) (string-search "setGrammar" l))
                           (split-string (tome-test--log) "\n"))))
       (should (string-match-p "setGrammar awake (grammar)" line))
       (should-not (string-search "<emacs>" line))))))

(ert-deftest tome-log-keeps-the-helper-stderr ()
  (tome-test-with-fresh-log
   (tome-test-with-helper (list '((stderr . "model failed to load")) '((exit . 1)))
     ;; stderr is its own pipe, so it can be read after the exit.
     (tome-test--wait (lambda () (and (not (incant-running-p))
                                         (string-search "model failed to load" (tome-test--log))))))))

(ert-deftest tome-log-drops-the-oldest-lines ()
  (tome-test-with-fresh-log
   (let ((incant-log-max-size 2000))
     (tome-test-with-helper
         (append (mapcar (lambda (i) `((stderr . ,(format "line %03d %s" i (make-string 40 ?x)))))
                         (number-sequence 1 200))
                 '(((exit . 0))))
       (tome-test--wait (lambda () (string-search "line 200" (tome-test--log))))
       (let ((log (tome-test--log)))
         (should (<= (length log) 2000))
         (should-not (string-search "line 001" log))
         (should (string-match-p "\\`[0-9:.]+ " log)))))))

(ert-deftest tome-bridge-switches-the-vocabulary-with-the-speech-mode ()
  (tome-test-with-helper (list '((initialize . ((capabilities . ((dictation . t))))))
                                  tome-test--listening
                                  (tome-test--phrase "dictation mode") '((wait_for . "setContext") (count . 2))
                                  (tome-test--phrase "see you") (tome-test--phrase "command mode")
                                  '((wait_for . "setContext") (count . 3)) (tome-test--phrase "hello again"))
    (goto-char (point-max))
    (tome-test--wait (lambda () (= 4 (length (tome-test--answers received)))))
    (should (equal (tome-test--contexts sent) '("awake" "dictation" "awake")))
    ;; Each grammar is sent once, and listened with again by name.
    (should (equal (mapcar (lambda (p) (alist-get 'name p)) (funcall sent "setGrammar")) '("awake" "dictation")))
    (should (equal (buffer-string) "alpha beta gamma\nsee you"))))

(ert-deftest tome-bridge-switches-the-vocabulary-when-a-command-changes-the-mode ()
  (tome-test-with-helper (list tome-test--listening)
    (tome-test--wait (lambda () (eq (incant-status) 'awake)))
    (let ((overriding-terminal-local-map (define-keymap "<tome-test-elisp>" #'emacs-lisp-mode)))
      (execute-kbd-macro [tome-test-elisp]))
    (tome-test--wait (lambda () (= 2 (length (funcall sent "setContext")))))
    (should (equal (tome-test--contexts sent) '("awake" "code")))))

(ert-deftest tome-bridge-sends-the-vocabulary-a-command-changed-before-its-answer ()
  "The helper hears speech after a phrase once it is answered."
  (incant-define-commands 'tome-test '(("lisp now" emacs-lisp-mode)))
  (unwind-protect
      (tome-test-with-helper (list tome-test--listening (tome-test--phrase "lisp now"))
        (tome-test--wait (lambda () (tome-test--answers received)))
        (let* ((messages (funcall received))
               (context (seq-position messages "code" (lambda (m code)
                                                      (equal (alist-get 'grammars (alist-get 'params m)) (vector code)))))
               (answer (seq-position messages nil (lambda (m _) (and (alist-get 'id m) (not (alist-get 'method m)))))))
          (should (eq major-mode 'emacs-lisp-mode))
          (should (and context answer (< context answer)))))
    (incant-define-commands 'tome-test nil)))

(ert-deftest tome-bridge-sends-a-modules-templates-while-it-is-enabled ()
  (phony-define-module tome-test-module)
  (unwind-protect
      (progn
        (eval '(incant-template awake ("zork frob") :module tome-test-module) t)
        (tome-test-with-helper (list tome-test--listening)
          (tome-test--wait (lambda () (eq (incant-status) 'awake)))
          (let ((templates (lambda ()
                             (tome-test--settle)
                             (mapcar (lambda (p)
                                       (seq-some (lambda (tm) (equal (alist-get 'id tm) "{zork frob}"))
                                                 (alist-get 'templates (alist-get 'grammar p))))
                                     (funcall sent "setGrammar"))))
                (inhibit-message t))
            (should (equal (funcall templates) '(nil)))
            (phony-enable-module 'tome-test-module)
            (incant--send-vocabulary)
            (should (equal (funcall templates) '(nil t)))
            (phony-disable-module 'tome-test-module)
            (incant--send-vocabulary)
            (should (equal (funcall templates) '(nil t nil))))))
    (let ((inhibit-message t)) (phony-disable-module 'tome-test-module))
    (phony-remove-rule 'tome-awake/zork-frob)
    (phony-remove-rule 'tome-literal/zork-frob)))

(ert-deftest tome-bridge-sends-the-vocabulary-once-when-ready ()
  "Even when a slot's words change as the helper starts."
  (let ((incant--slot-providers (cons (cons "tome-test-slot" (lambda () '("frob"))) incant--slot-providers)))
    (unwind-protect
        (tome-test-with-helper (list tome-test--listening)
          (tome-test--wait (lambda () (eq (incant-status) 'awake)))
          (tome-test--settle)
          (should (= 1 (length (funcall sent "setGrammar"))))
          (should-not (tome-test--fields sent "updateGrammar" 'lists)))
      (incant-grammar-unset-runtime-slots '("tome-test-slot")))))

(ert-deftest tome-bridge-refuses-dictation-without-the-model ()
  (tome-test-with-helper (list tome-test--listening (tome-test--phrase "dictation mode"))
    (tome-test--wait (lambda () (tome-test--answers received)))
    (should (eq incant-speech-mode 'command))
    (should (equal (tome-test--contexts sent) '("awake")))
    (should (nth 2 (car (tome-test--answers received))))))

(ert-deftest tome-loading-changes-nothing-until-the-mode-is-on ()
  (let* ((check "(progn (require 'tome)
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
