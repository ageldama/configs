;; -*- lexical-binding: t; -*-

(require 'seq)
(require 'compile)



(defmacro defined-symbol-value (sym)
  "`sym'이 defined이면, 심볼평가한 값 (아니면 nil)"
  `(and (boundp ,sym)
        (symbol-value ,sym)))


(defmacro glob-first-file (&rest file-globs)
  "(다수의) `file-globs`에 매칭되는 첫번째만"
  `(seq-first (append
           ,@(mapcar (lambda (file-glob)
                       `(file-expand-wildcards ,file-glob))
                     file-globs))))


(defun buffer-path-and-line-col ()
  (interactive)
  (let ((pos (format "%s\t%s\t%s" (or (buffer-file-name) default-directory)
                     (line-number-at-pos) (current-column))))
    (kill-new pos)
    (message "Path (Yanked): %s" pos)))


(defun reload-emacs-rc ()
  (interactive)
  (load-file "~/.emacs"))


(defmacro def-compile-no-arg-cmd (name &rest body)
  (let ((cmd (gensym "cmd-"))
        (arg (gensym "arg-")))
    `(defun ,name (,arg)
       (interactive "P")
       (let ((,cmd ,@body))
         (unless (null ,arg)
           (setf ,cmd
                 (read-string "[git-cmd]: " ,cmd)))
         (compile ,cmd)))))


(defun %ag-parse-ag-requires-elapseds ()
  (interactive)
  (let ((tmp-fn (make-temp-file "ag-messages-")))
    (message "TMP: %s" tmp-fn)
    (with-current-buffer "*Messages*"
      (write-region nil nil tmp-fn))
    (let ((sh-cmd (format "cat '%s' | perl '%s' ; rm -v '%s'"
                          tmp-fn
                          (concat %ag-myself-dir
                                  "../scripts/parse-ag-requires-elapsed.pl")
                          tmp-fn)))
      (shell-command sh-cmd "*ag-requires-elapsed*")
      )))


(defun ag-project/cur-dir ()
  "현재 버퍼의 project-root-dir OR cwd"
  (let ((proj-dir (cdr (project-current nil)))) ; nil = no-prompt
    ;; fallback to directory of current buffer:
    (unless proj-dir
      (setf proj-dir (expand-file-name default-directory)))
    (message "%s" proj-dir)))



(defun ag/compile-on-file (filename)
  (when (and filename
             (y-or-n-p (message "M-x compile %s" filename)))
    (compile filename)))


(defun ag/compile-current-buffer ()
  (interactive)
  (let ((fn (buffer-file-name (current-buffer))))
    (ag/compile-on-file fn)))


(defun ag/compile-current-dired-file ()
  (let ((fn (dired-get-filename)))
    (ag/compile-on-file fn)))



(defun ag/touch-current-file ()
  (interactive)
  (set-file-times (buffer-file-name)))





(require 'url)
(require 'json)
(require 'cl-lib)



(defun wttr-get-json ()
  (let* ((base-url "https://wttr.in/")
         (qs (url-build-query-string '(("format" "j1"))))
         (url* (concat base-url "?" qs))
         ;; (url-request-extra-headers '(("User-Agent" . "curl/8.0.0")
         ;;                              ("Accept" . "application/json")
         ;;                              ))
         (buf (url-retrieve-synchronously url* t t))
         (json-object-type 'alist)
         (json-key-type 'symbol))
    (when buf
      (with-current-buffer buf
        (let ((status url-http-response-status)
              (data nil))
          (cl-assert (eq 200 status) t)
          (goto-char (point-min))
          (when (re-search-forward "\r?\n\r?\n" nil t)
            (setq data (json-read)))
          (kill-buffer buf)
          (list :status status :data data))))))


(defun wttr-get-simple ()
  (let* ((data (plist-get (wttr-get-json) :data))
         (today (aref (alist-get 'weather data) 0))
         (min-c (alist-get 'mintempC today))
         (max-c (alist-get 'maxtempC today))
         (sun-hour (alist-get 'sunHour today)))
    (list :min-temp-c min-c
          :max-temp-c max-c
          :sun-hours sun-hour)))


(defun wttr-insert-text-simple ()
  (interactive)
  (let ((data (wttr-get-simple)))
    (insert (format "최저 %s°C / 최고 %s°C / 일조시간 %s"
                    (plist-get data :min-temp-c)
                    (plist-get data :max-temp-c)
                    (plist-get data :sun-hours)))))






(provide 'ag-el)
