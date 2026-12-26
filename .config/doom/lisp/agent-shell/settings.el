;;; lisp/agent-shell/settings.el -*- lexical-binding: t; -*-

(setq agent-shell-busy-indicator-frames
      (lambda () (if (agent-shell-session-id) "⧖" "☍")))

(setq agent-shell-prompt-busy-frames
      (lambda () (if (agent-shell-session-id) "⧖" "☍")))

(after! agent-shell
  ;; ----------------- Agent specific configurations ------------------
  ;; ------------------ Claude code -----------------------
  ;; (setq agent-shell-claude-environment
  ;;       (agent-shell-make-environment-variables
  ;;        "CLAUDE_CODE_USE_BEDROCK" "1"
  ;;        "AWS_REGION" "us-east-1"))

  ;; ------------------ Cursor -----------------------
  (setq agent-shell-cursor-authentication
        (agent-shell-cursor-make-authentication :login t))

  ;; ------------------ Antigravity ------------------
  (setq agent-shell-antigravity-authentication
        (agent-shell-antigravity-make-authentication :login t))

  (with-eval-after-load 'agent-shell-viewport
    (define-derived-mode agent-shell-viewport-edit-mode markdown-mode "agent Shell Viewport (Edit)"
    "Major mode for composing agent-shell prompts."
    :interactive nil))
  )
