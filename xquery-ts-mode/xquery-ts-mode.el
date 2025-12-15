;;; snippets/basex-mode/xquery-ts-mode.el -*- lexical-binding: t; -*-

(require 'xquery-mode)

(defface xquery-font-lock-variable-name '((t :foreground "skyblue")) "Face for highlighting variable definitions in Xquery"
  :group 'xquery-faces)

(defface xquery-font-lock-variable-use '((t :foreground "lightgreen")) "Face for highlighting variable definitions in Xquery"
  :group 'xquery-faces)
(defvar xquery-ts-font-lock-rules
  '(:language xquery
    :override t
    :feature delimiter
    (["<" ">" "/>" "</"] @font-lock-bracket-face)
    :language xquery
    :feature identifier
    ((identifier) @font-lock-constant-face)

    :language xquery
    :override t
    :feature function_call
    ((function_call ((identifier)* ":"* (identifier)) @font-lock-function-call-face))
    :language xquery
    :override t
    :feature comment
    ((comment) @font-lock-comment-face)
    :language xquery
    :override t
    :feature var_ref
    ((var_ref) @xquery-font-lock-variable-use)
    :language xquery
    :override t
    :feature tag
    ((start_tag "<" ncname: (identifier) @nxml-name ">"))
    :language xquery
    :override t
    :feature declaration
    ([
      (let_binding "$" @xquery-font-lock-variable-name ncname: (identifier) @xquery-font-lock-variable-name)
      ])
    :language xquery
    :override t
    :feature string_literal
    ((string_literal) @font-lock-string-face)
    :language xquery
    :override t
    :feature flwor
    ([(let_clause ("let" @font-lock-keyword-face))
      (return_clause ("return" @font-lock-keyword-face ))
      (where_clause ("where" @font-lock-keyword-face))
      (order_by_clause ("order" "by" @font-lock-keyword-face) @font-lock-keyword-face)]
     )))

(defun xquery-ts-setup ()
  "Setup treesit for xquery-ts-mode."
  (setq-local treesit-font-lock-feature-list
              '((comment var_ref identifier declaration tag function_call string_literal flwor)
                (constant tag attribute)
                (delimiter)))
  (setq-local treesit-font-lock-settings
              (apply #'treesit-font-lock-rules
                     xquery-ts-font-lock-rules))
  (treesit-major-mode-setup))

(define-derived-mode xquery-ts-mode xquery-mode "XQuery[ts]"
  "Major mode for editing XQuery with tree-sitter"
  :syntax-table xquery-mode-syntax-table
  (setq-local font-lock-defaults nil)
  (when (treesit-ready-p 'xquery)
    (treesit-parser-create 'xquery)
    (xquery-ts-setup))
  )

(provide 'xquery-ts-mode)
