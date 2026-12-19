;;; tome-chains-incant-test.el --- Chains tests run through incant.el -*- lexical-binding: t -*-

(require 'tome-test-helpers)

(ert-deftest tome-chain-keeps-its-vocabulary-until-the-last-command ()
  (tome-test-at "alpha bravo\n" "bravo"
    (let* ((events nil)
           (record (lambda (text _result) (push text events)))
           (incant--context 'awake)
           (incant--sent-base (list (incant-grammar-base-change)))
           (incant--sent nil))
      (cl-letf (((symbol-function 'incant-running-p) (lambda () t))
                ((symbol-function 'incant--request)
                 (lambda (method params &rest _)
                   (when (equal method "setContext")
                     (push (list 'sent (aref (alist-get 'grammars params) 0)) events)))))
        (add-hook 'tome-ert-command-functions record)
        (add-hook 'post-command-hook #'incant--after-command)
        (unwind-protect (tome-test-from-timer "force python then chuck air")
          (remove-hook 'post-command-hook #'incant--after-command)
          (remove-hook 'tome-ert-command-functions record)))
      (should (equal (nreverse events) '("force python" "chuck air" (sent "code"))))
      (should (equal (buffer-string) "bravo\n")))))

(provide 'tome-chains-test-incant)
