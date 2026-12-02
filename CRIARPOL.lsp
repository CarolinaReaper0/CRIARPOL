;--------------------------------------------------------
; CRIARPOL
; Version: 1.0.0
; Author: @CarolinaReaper0
;
; Comando: CRIARPOL
; A rotina foi desenvolvida para automatizar a identificação de áreas fechadas em desenhos CAD e converter seus contornos em polilinhas fechadas
;
; Licença: MIT
; https://github.com/CarolinaReaper0/CRIARPOL/
;--------------------------------------------------------

(defun c2p:entities-after (before / e result)
  (setq e (if before (entnext before) (entnext)))
  (while e (setq result (cons e result) e (entnext e)))
  (reverse result))

(defun c2p:type-is (ename types)
  (member (cdr (assoc 0 (entget ename))) types))

(defun c2p:erase-list (items)
  (foreach item items (if (and item (entget item)) (entdel item))))

(defun c2p:selection-list (ss / n result)
  (setq n 0)
  (repeat (sslength ss)
    (setq result (cons (ssname ss n) result) n (1+ n)))
  result)

(defun c2p:safearray-list (value)
  (if (= (type value) 'VARIANT)
    (setq value (vlax-variant-value value)))
  (vlax-safearray->list value))

(defun c2p:selection-bounds (items / obj lo hi lo-list hi-list mn mx)
  (foreach item items
    (setq obj (vlax-ename->vla-object item))
    (vla-GetBoundingBox obj 'lo 'hi)
    (setq lo-list (c2p:safearray-list lo)
          hi-list (c2p:safearray-list hi))
    (if mn
      (setq mn (mapcar 'min mn lo-list) mx (mapcar 'max mx hi-list))
      (setq mn lo-list mx hi-list)))
  (list mn mx))

(defun c2p:hatch-key (ename / obj lo hi lo-list hi-list area)
  (setq obj (vlax-ename->vla-object ename))
  (vla-GetBoundingBox obj 'lo 'hi)
  (setq lo-list (c2p:safearray-list lo)
        hi-list (c2p:safearray-list hi)
        area    (vla-get-Area obj))
  (mapcar '(lambda (x) (rtos x 2 6)) (append (list area) lo-list hi-list)))

(defun c2p:make-probe-hatches (mn mx count / dx dy step nx ny ix iy point
                                before made hatch key keys result attempt)
  (setq dx (abs (- (car mx) (car mn)))
        dy (abs (- (cadr mx) (cadr mn))))
  (if (or (< dx 1e-9) (< dy 1e-9))
    nil
    (progn
      (setq step (/ (max dx dy) (float count))
            nx   (max 1 (fix (/ dx step)))
            ny   (max 1 (fix (/ dy step)))
            ix   0)
      (while (< ix nx)
        (setq iy 0)
        (while (< iy ny)
          (setq point (list (+ (car mn) (* (+ ix 0.5) step))
                            (+ (cadr mn) (* (+ iy 0.5) step))
                            0.0)
                before (entlast)
                attempt (vl-catch-all-apply 'vl-cmdf
                          (list "_.-HATCH" point "")))
          (if (not (vl-catch-all-error-p attempt))
            (foreach hatch (c2p:entities-after before)
              (if (c2p:type-is hatch '("HATCH"))
                (progn
                  (setq key (c2p:hatch-key hatch))
                  (if (member key keys)
                    (entdel hatch)
                    (setq keys (cons key keys) result (cons hatch result)))))))
          (setq iy (1+ iy)))
        (setq ix (1+ ix)))
      (reverse result))))

(defun c:CRIARPOL (/ *error* doc oldvars src source bounds mn mx probe-count
                    hatches hatch boundary-before created new-boundaries cnt tempHatches)
  (setq doc (vla-get-ActiveDocument (vlax-get-acad-object))
        oldvars (mapcar '(lambda (v) (cons v (getvar v)))
                        '(CMDECHO HPNAME HPASSOC HPISLANDDETECTION PEDITACCEPT)))
  
  (defun *error* (msg)
    (foreach pair oldvars (setvar (car pair) (cdr pair)))
    (vla-EndUndoMark doc)
    (if (and msg (not (wcmatch (strcase msg) "*CANCEL*,*EXIT*")))
      (prompt (strcat "\nCRIARPOL error: " msg)))
    (princ))

  (prompt "\nSelect all fragmented geometry surrounding the areas: ")
  (setq src (ssget '((0 . "LINE,ARC,CIRCLE,ELLIPSE,LWPOLYLINE,POLYLINE,SPLINE"))))
  
  (if (not src)
    (prompt "\nNothing selected; no drawing objects were changed.")
    (progn
      (setq probe-count 40
            source      (c2p:selection-list src)
            bounds      (c2p:selection-bounds source)
            mn          (car bounds)
            mx          (cadr bounds))
      
      (vla-StartUndoMark doc)
      (setvar 'CMDECHO 0)
      (setvar 'HPNAME "SOLID")
      (setvar 'HPASSOC 0)
      (setvar 'HPISLANDDETECTION 0)
      (setvar 'PEDITACCEPT 1)
      
      (prompt "\nDetecting enclosed areas and generating boundaries...")
      (setq hatches (c2p:make-probe-hatches mn mx probe-count))
      
      (if hatches
        (progn
          (setq cnt 0
                tempHatches hatches)
          
          (foreach hatch hatches
            (setq boundary-before (entlast))
            
            ;; Generate boundary polylines from the probe hatches
            (if (not (vl-catch-all-error-p
                       (vl-catch-all-apply 'vl-cmdf
                         (list "_.HATCHEDIT" hatch "_boundary" "_polyline" "_yes"))))
              (setq cnt (1+ cnt))
            )
            
            (setq created (c2p:entities-after boundary-before)
                  new-boundaries
                    (append
                      (vl-remove-if-not
                        '(lambda (e) (c2p:type-is e '("LWPOLYLINE" "POLYLINE" "REGION")))
                        created)
                      new-boundaries)))

          ;; Delete the temporary probe hatches used to find boundaries
          (c2p:erase-list tempHatches)

          ;; Delete the original fragmented source linework
          (c2p:erase-list source)

          (prompt
            (strcat
              "\nSuccessfully created "
              (itoa (length new-boundaries))
              " boundary polylines and deleted original fragmented lines.")))
        (prompt
          "\nNo enclosed areas were detected; source geometry was retained."))

      (foreach pair oldvars (setvar (car pair) (cdr pair)))
      (vla-EndUndoMark doc)))
  (princ))

(prompt "\nCRIARPOL command loaded successfully. Run with CRIARPOL command.")
(princ)