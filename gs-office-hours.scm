#!/usr/bin/env -S guile -s
!#

;; Group Scholar Office Hours Ledger

(use-modules (ice-9 format)
             (ice-9 rdelim)
             (ice-9 popen)
             (srfi srfi-1)
             (srfi srfi-19)
             (office-hours core))

(define (env key)
  (or (getenv key) ""))

(define (require-env keys)
  (let ((missing (filter (lambda (k) (string=? "" (env k))) keys)))
    (when (pair? missing)
      (format (current-error-port)
              "Missing required environment variables: ~a~%"
              (string-join missing ", "))
      (exit 2))))

(define (run-psql sql)
  (require-env '("PGHOST" "PGPORT" "PGUSER" "PGPASSWORD" "PGDATABASE"))
  (let* ((cmd (list "psql" "-X" "-q" "-t" "-A" "-F" "|" "-c" sql))
         (pipe (apply open-pipe* OPEN_READ cmd))
         (output (read-string pipe))
         (status (close-pipe pipe)))
    (if (zero? status)
        (string-trim-both output)
        (begin
          (format (current-error-port) "psql failed (status ~a).~%" status)
          (exit 3)))))

(define (run-psql-no-output sql)
  (require-env '("PGHOST" "PGPORT" "PGUSER" "PGPASSWORD" "PGDATABASE"))
  (let* ((cmd (list "psql" "-X" "-q" "-c" sql))
         (status (apply system* cmd)))
    (if (zero? status)
        #t
        (begin
          (format (current-error-port) "psql failed (status ~a).~%" status)
          (exit 3)))))

(define (print-rows title rows)
  (format #t "~a~%" title)
  (if (string=? rows "")
      (format #t "(none)~%")
      (for-each
       (lambda (line) (format #t "- ~a~%" line))
       (string-split rows #\newline))))

(define (usage)
  (format #t "Group Scholar Office Hours Ledger\n")
  (format #t "Usage:\n")
  (format #t "  gs-office-hours add-slot <date> <start> <end> <mentor> <location> <mode> <capacity>\n")
  (format #t "  gs-office-hours list-slots [from-date] [to-date]\n")
  (format #t "  gs-office-hours book <slot-id> <scholar-name> <scholar-email>\n")
  (format #t "  gs-office-hours checkin <booking-id> <attended:true|false>\n")
  (format #t "  gs-office-hours summary [from-date] [to-date]\n")
  (format #t "Env vars: PGHOST PGPORT PGUSER PGPASSWORD PGDATABASE\n"))

(define (add-slot args)
  (when (< (length args) 7)
    (usage)
    (exit 1))
  (let* ((date (parse-date (list-ref args 0)))
         (start (parse-time (list-ref args 1)))
         (end (parse-time (list-ref args 2)))
         (mentor (list-ref args 3))
         (location (list-ref args 4))
         (mode (list-ref args 5))
         (capacity (string->number (list-ref args 6))))
    (when (or (not capacity) (< capacity 1))
      (format (current-error-port) "Capacity must be a positive integer.~%")
      (exit 2))
    (let* ((sql (build-insert "slots"
                              '("slot_date" "start_time" "end_time" "mentor_name" "location" "mode" "capacity")
                              (list date start end mentor location mode capacity)))
           (result (run-psql sql)))
      (format #t "Slot created with id ~a\n" result))))

(define (list-slots args)
  (let* ((from-date (if (>= (length args) 1) (parse-date (list-ref args 0)) ""))
         (to-date (if (>= (length args) 2) (parse-date (list-ref args 1)) ""))
         (where (cond
                 ((and (string<> from-date "") (string<> to-date ""))
                  (format #f "WHERE slot_date BETWEEN ~a AND ~a" (sql-quote from-date) (sql-quote to-date)))
                 ((string<> from-date "")
                  (format #f "WHERE slot_date >= ~a" (sql-quote from-date)))
                 (else "")))
         (sql (format #f
                      "SELECT id || '|' || slot_date || ' ' || start_time || '-' || end_time || ' | ' || mentor_name || ' | ' || mode || ' | cap ' || capacity || ' | ' || location
                       FROM ~a.slots
                       ~a
                       ORDER BY slot_date, start_time
                       LIMIT 25;"
                      schema-name where))
         (rows (run-psql sql)))
    (print-rows "Upcoming slots:" rows)))

(define (book-slot args)
  (when (< (length args) 3)
    (usage)
    (exit 1))
  (let* ((slot-id (list-ref args 0))
         (name (list-ref args 1))
         (email (list-ref args 2))
         (sql (build-insert "bookings"
                            '("slot_id" "scholar_name" "scholar_email")
                            (list slot-id name email)))
         (result (run-psql sql)))
    (format #t "Booking created with id ~a\n" result)))

(define (checkin args)
  (when (< (length args) 2)
    (usage)
    (exit 1))
  (let* ((booking-id (list-ref args 0))
         (attended-str (string-downcase (list-ref args 1)))
         (attended (cond ((string=? attended-str "true") "true")
                         ((string=? attended-str "false") "false")
                         (else
                          (format (current-error-port) "Attended must be true or false.~%")
                          (exit 2))))
         (sql (format #f "UPDATE ~a.bookings SET attended = ~a WHERE id = ~a;"
                      schema-name attended booking-id)))
    (run-psql-no-output sql)
    (format #t "Booking ~a updated.\n" booking-id)))

(define (summary args)
  (let* ((from-date (if (>= (length args) 1) (parse-date (list-ref args 0)) ""))
         (to-date (if (>= (length args) 2) (parse-date (list-ref args 1)) ""))
         (where (cond
                 ((and (string<> from-date "") (string<> to-date ""))
                  (format #f "WHERE s.slot_date BETWEEN ~a AND ~a" (sql-quote from-date) (sql-quote to-date)))
                 ((string<> from-date "")
                  (format #f "WHERE s.slot_date >= ~a" (sql-quote from-date)))
                 (else "")))
         (sql (format #f
                      "SELECT s.mentor_name || '|' || COUNT(b.id) || ' bookings' || ' | ' || COALESCE(SUM(CASE WHEN b.attended THEN 1 ELSE 0 END), 0) || ' attended'
                       FROM ~a.slots s
                       LEFT JOIN ~a.bookings b ON b.slot_id = s.id
                       ~a
                       GROUP BY s.mentor_name
                       ORDER BY s.mentor_name;"
                      schema-name schema-name where))
         (rows (run-psql sql)))
    (print-rows "Mentor summary:" rows)))

(define (main)
  (let ((args (command-line)))
    (if (< (length args) 2)
        (usage)
        (let ((cmd (list-ref args 1))
              (rest (drop args 2)))
          (cond
           ((string=? cmd "add-slot") (add-slot rest))
           ((string=? cmd "list-slots") (list-slots rest))
           ((string=? cmd "book") (book-slot rest))
           ((string=? cmd "checkin") (checkin rest))
           ((string=? cmd "summary") (summary rest))
           (else (usage)))))))

(main)
