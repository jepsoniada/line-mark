(defun line--forward-char () (interactive))
(defun line--backward-char () (interactive))
(defun line--right-char () (interactive))
(defun line--left-char () (interactive))

(defun line--next-line ()
  (interactive)
  (next-line)
  (when (= (line-number-at-pos (point))
           (line-number-at-pos (mark)))
    (next-line)))

(defun line--previous-line ()
  (interactive)
  (previous-line)
  (when (= (line-number-at-pos (point))
           (line-number-at-pos (mark)))
    (previous-line)))

(defvar-keymap line-mark-mode-map)

(keymap-set line-mark-mode-map "<remap> <forward-char>"  #'line--forward-char)
(keymap-set line-mark-mode-map "<remap> <backward-char>" #'line--backward-char)
(keymap-set line-mark-mode-map "<remap> <right-char>"    #'line--right-char)
(keymap-set line-mark-mode-map "<remap> <left-char>"     #'line--left-char)
(keymap-set line-mark-mode-map "<remap> <next-line>"     #'line--next-line)
(keymap-set line-mark-mode-map "<remap> <previous-line>" #'line--previous-line)

(define-minor-mode line-mark-mode
  "mark based on lines instead of characters"
  :lighter nil
  (when line-mark-mode
    (add-hook 'deactivate-mark-hook
              (lambda () (line-mark-mode -1)))
    (if (region-active-p)
      (let ((min (min (point) (mark))))
        (dotimes (_ 2)
          (exchange-point-and-mark)
          (if (= (point) min)
            (beginning-of-line)
            (condition-case nil
                (progn
                  (next-line)
                  (beginning-of-line))
              (end-of-buffer (progn
                               (end-of-line)))))))
      (let ((edge-p nil))
        (if edge-p
          (end-of-line)
          (condition-case nil
              (progn
                (next-line)
                (beginning-of-line))
            (end-of-buffer (progn
                             (end-of-line)
                             (setf edge-p t)))))
        (push-mark (point) t t)
        (if edge-p
          (beginning-of-line)
          (condition-case nil
              (previous-line)
            (beginning-of-buffer (progn
                                   (beginning-of-line)
                                   (setf edge-p t)))))))
    (message "Mark set (line mode)")))

(provide 'line-mark)
