;;; Keep this module small. Another use of R1 in the same C host can
;;; mask a missing reload of the foreign result in single-host builds.
(define status (c-lambda () int "___result = 0;"))
(exit (status))
