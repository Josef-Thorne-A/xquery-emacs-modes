;;; snippets/basex-mode/basex-repl.el -*- lexical-binding: t; -*-

(defvar basex-buffer-name "*BaseX-repl*")

(defvar basex-cli-file-path "/home/josef/basex/bin/basexclient")

(defvar basex-cli-arguments '("-Uadmin" "-Ptest"))

(defvar basex-mode-map
  (let ((map (nconc (make-sparse-keymap) comint-mode-map)))
    ;; example definition
    (define-key map "\t" 'completion-at-point)
    map) "Basic mode map for `run-basex-cli'.")

(defvar basex-prompt-regexp "\\(^> \\)")

(defun run-basex ()
  "Run an inferior instance of `basex-cli' inside Emacs."
  (interactive)
  (let* ((basex-program basex-cli-file-path)
         (buffer (get-buffer-create basex-buffer-name))
         (proc-alive (comint-check-proc buffer))
         (process (get-buffer-process buffer)))
    ;; if the process is dead then re-create the process and reset the
    ;; mode.
    (unless proc-alive
      (with-current-buffer buffer
        (apply 'make-comint-in-buffer "Basex" buffer
               basex-program nil basex-cli-arguments)
        (basex-repl-mode)))
    ;; Regardless, provided we have a valid buffer, we pop to it.
    (when buffer
      (pop-to-buffer buffer))))

(defun basex-repl--initialize ()
  (setq comint-process-echoes t)
  (setq comint-use-prompt-regexp t))
(define-derived-mode basex-repl-mode comint-mode "BaseX Repl"
  "Major mode for basexclient repl
  \\<cassandra-mode-map>"
  (setq comint-prompt-regexp basex-prompt-regexp)
  (setq comint-prompt-read-only t)
  (set (make-local-variable 'paragraph-separate) "\\'")
  (set (make-local-variable 'font-lock-defaults) '(basex-font-lock-keywords t))
  (set (make-local-variable 'paragraph-start) basex-prompt-regexp)
  )


(defun basex-execute-xquery-region (start end)
  (interactive "r")
  (let ((source-buffer (current-buffer)))
    (run-basex)
    (let* ((basex-buffer (get-buffer "*BaseX-repl*"))
           )
      (with-current-buffer basex-buffer
        (comint-goto-process-mark)
        (insert "XQUERY ")
        (insert-buffer-substring source-buffer start end )
        (comint-send-input)
        ))
    (pop-to-buffer source-buffer)
    )
  )
1

(defvar basex-font-lock-keywords
  (list
   `(,(concat "\\_<" (regexp-opt xquery-mode-keywords) "\\_>") . font-lock-keyword-face))
  "Additional expressions to highlight in `BaseX-mode'.")

(provide 'basex-repl)
