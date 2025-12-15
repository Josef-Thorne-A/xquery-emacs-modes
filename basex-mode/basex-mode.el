;;; snippets/basex-mode.el -*- lexical-binding: t; -*-
(require 'network-stream)
(require 'xquery-ts-mode)
(defconst +null+ "\0" "Null code")

(defvar basex-last-query-id nil "The id of the last query recevied")

(defvar basex-session-list nil "list of open sessions")

(defvar basex-current-session nil)
;; TODO, define a session alist that is modified to indicate process filter state

(defun ordinary-insertion-filter (proc string)
  (let ((moving (= (point) (process-mark proc))))
    (save-excursion
      ;; Insert the text, advancing the process marker.
      (goto-char (process-mark proc))
      (insert string)
      (set-marker (process-mark proc) (point)))
    (if moving (goto-char (process-mark proc)))))

(defun basex-send-string (session string)
  (progn
    (with-current-buffer (get-buffer-create "basex-input-buffer") (insert (concat string "\n"))
                         (process-send-string session (concat string +null+)))))

(defun basex-send-string-get-response (session string)
  (with-current-buffer (get-buffer-create "basex-input-buffer")
    (insert "\n")
    (insert (string))
    (network-stream-command session (concat string +null+) "\0")))

(defun basex-process-filter (session response)
  (when (buffer-live-p (process-buffer session))
    (with-current-buffer (process-buffer session)
      (cond
       ((string-match "\\(BaseX:[0-9]+\\)\0" response)
        (let*
            (
             (realm-and-nonce (string-split (match-string 1 response) ":"))
             (realm (car realm-and-nonce))
             (nonce (cadr realm-and-nonce))
             (login (concat (md5 (concat (md5 (concat "admin:" realm ":test")) nonce)))))
          (progn
            (basex-send-string session "admin")
            (basex-send-string session login)
            (ordinary-insertion-filter session response)
            )))
       ('t (ordinary-insertion-filter session response))
       ))))

(defun basex-send-command (basex-session string)
  (basex-send-string-get-response basex-session
                                  (concat "\000" string)))


(defun basex-send-command-interactive (start end) (interactive "r")
       (let* ((region (buffer-substring start end))
              (response (basex-send-command basex-session region)))
         (string-match "^\\([0-9]+\\)\0" response)
         (with-current-buffer (get-buffer-create "basex-results")
           (let* ((query-id (match-string 1 response))
                  (query-result
                   (basex-send-string-get-response
                    basex-session
                    (concat "\005" query-id)
                    ))
                  (query-info
                   (basex-send-string-get-response
                    basex-session
                    (concat "\006" query-id)
                    ))
                  (inhibit-read-only t))
             (display-buffer "basex-results")
             (erase-buffer)
             (insert (substring query-result 0 -1))
             (with-current-buffer (get-buffer-create "basex-info")
               (erase-buffer)
               (insert (substring query-info 0 -1)))
             )
           (nxml-mode)
           (read-only-mode)
           )))
(defvar basex-font-lock-keywords
  (list
   `(,(concat "\\_<" (regexp-opt xquery-mode-keywords) "\\_>") . font-lock-keyword-face))
  "Additional expressions to highlight in `BaseX-mode'.")


;; (set-process-filter (setq basex-session  (open-network-stream
;;                                           "basex-session"
;;                                           "basex-session-buffer"
;;                                           "localhost"
;;                                           "1984"
;;                                           :nowait t
;;                                           :coding 'utf-8
;;                                           :greeting +null+
;;                                           :stop nil
;;                                           :type 'network
;;                                           :host 'local)) 'basex-process-filter)

(define-derived-mode basex-mode xquery-ts-mode "BaseX" "A mode for basex xquery buffers"
  (set-process-filter (setq basex-session  (open-network-stream
                                            "basex-session"
                                            "basex-session-buffer"
                                            "localhost"
                                            "1984"
                                            :nowait t
                                            :coding 'utf-8
                                            :greeting +null+
                                            :stop nil
                                            :type 'network
                                            :host 'local)) 'basex-process-filter)
  )

(provide 'basex-mode)
