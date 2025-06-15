(use-modules (ice-9 ftw))

(add-to-load-path (string-append (dirname (car (command-line))) "/../lib"))

(use-modules (srfi srfi-64)
             (office-hours core))

(test-begin "office-hours-core")

(test-equal "sql-quote escapes"
  "'O''Brien'"
  (sql-quote "O'Brien"))

(test-equal "build-insert shapes"
  "INSERT INTO gs_office_hours.slots (slot_date, start_time) VALUES ('2026-02-10', '09:00') RETURNING id;"
  (build-insert "slots" '("slot_date" "start_time") '("2026-02-10" "09:00")))

(test-equal "parse-date passthrough" "2026-02-10" (parse-date "2026-02-10"))
(test-equal "parse-time passthrough" "09:00" (parse-time "09:00"))

(test-end "office-hours-core")
