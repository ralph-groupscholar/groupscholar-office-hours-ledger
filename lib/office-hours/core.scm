(define-module (office-hours core)
  #:export (schema-name sql-quote build-insert parse-date parse-time))

(use-modules (ice-9 regex))

(define schema-name "gs_office_hours")

(define (sql-quote value)
  (let* ((s (if (string? value) value (format #f "~a" value)))
         (escaped (regexp-substitute/global #f "'" s 'pre "''" 'post)))
    (string-append "'" escaped "'")))

(define (build-insert table columns values)
  (let ((cols (string-join columns ", "))
        (vals (string-join (map sql-quote values) ", ")))
    (format #f "INSERT INTO ~a.~a (~a) VALUES (~a) RETURNING id;" schema-name table cols vals)))

(define (parse-date date-str)
  (if (regexp-exec (make-regexp "^[0-9]{4}-[0-9]{2}-[0-9]{2}$") date-str)
      date-str
      (begin
        (format (current-error-port) "Invalid date: ~a (expected YYYY-MM-DD)~%" date-str)
        (exit 2))))

(define (parse-time time-str)
  (if (regexp-exec (make-regexp "^[0-9]{2}:[0-9]{2}$") time-str)
      time-str
      (begin
        (format (current-error-port) "Invalid time: ~a (expected HH:MM)~%" time-str)
        (exit 2))))
