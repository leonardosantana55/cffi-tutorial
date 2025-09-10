(asdf:load-system "cffi")

(defpackage :my-sdl-cffi
  (:use :common-lisp :cffi))

(in-package :my-sdl-cffi)

(define-foreign-library sdl2
  (t (:default "libSDL2")))

(use-foreign-library sdl2)

(foreign-funcall "SDL_Log" :string "hello from lisp")

;; Instead of using the SDL_INIT_VIDEO bitmask macro constant that is defined
;; in a header file at copile time and is not available in the shared lib of SDL2
;; https://github.com/libsdl-org/SDL/blob/main/include/SDL3/SDL_init.h
(defparameter *sdl-window* :pointer)
(defparameter *sdl-renderer* :pointer)

(defparameter *win-w* 512)
(defparameter *win-h* 512)

;; defun SDL-init
;; SDL_INIT_VIDEO = int 32
(foreign-funcall "SDL_Init" :int #x00000020)

;; 0x00000004 means SDL_WINDOW_SHOWN
;; https://wiki.libsdl.org/SDL2/SDL_WindowFlags
(defun sdl-init ()
  (defcenum sdl-window-flags
    (:shown 4))
  (setf *sdl-window* (foreign-funcall "SDL_CreateWindow"
                                      :string "lisp-test"
                                      :int 2000
                                      :int 100
                                      :int *win-w*
                                      :int *win-h*
                                      :int (foreign-enum-value 'sdl-window-flags :shown)
                                      :pointer))
  
  (setf *sdl-renderer* (foreign-funcall "SDL_CreateRenderer"
                                        :pointer *sdl-window*
                                        :int -1
                                        :int 2
                                        :pointer)))



(defclass line ()
  ((x1 :accessor line-x1 :initarg :x1)
  (y1 :accessor line-y1 :initarg :y1)
  (x2 :accessor line-x2 :initarg :x2)
  (y2 :accessor line-y2 :initarg :y2)))

(defparameter *line1* (make-instance 'line
                                     :x1 (/ *win-w* 2)
                                     :y1 (/ *win-h* 2)
                                     :x2 (+ 200 (/ *win-h* 2))
                                     :y2 (+ 100 (/ *win-h* 2))))
  
(defun transform-line (func line vec n-times)
  (dotimes (i n-times nil)
    (let ((new-vec (mapcar func
                           (list (line-x2 line)
                                 (line-x2 line))
                           vec)))
      (setf (line-x2 line) (nth 0 new-vec))
      (setf (line-y2 line) (nth 1 new-vec)))
    (sleep 0.2)))


(defun main ()
  (sdl-init)

  (loop
    (foreign-funcall "SDL_SetRenderDrawColor"
                     :pointer *sdl-renderer*
                     :int 0
                     :int 0
                     :int 0
                     :int 0)
    
    (foreign-funcall "SDL_RenderClear"
                     :pointer *sdl-renderer*)
    
    (foreign-funcall "SDL_SetRenderDrawColor"
                     :pointer *sdl-renderer*
                     :int 100
                     :int 100
                     :int 100
                     :int 0)
    
    (foreign-funcall "SDL_RenderDrawLine"
                     :pointer *sdl-renderer*
                     :int (line-x1 *line1*)
                     :int (line-y1 *line1*)
                     :int (line-x2 *line1*)
                     :int (line-y2 *line1*))
    
    (foreign-funcall "SDL_RenderPresent"
                     :pointer *sdl-renderer*)
    
    (sleep 0.1)))

(defun sdl-quit ()
  (foreign-funcall "SDL_DestroyRenderer" :pointer *sdl-renderer*)
  (foreign-funcall "SDL_DestroyWindow" :pointer *sdl-window*)
  (foreign-funcall "SDL_Quit"))


(sb-thread:make-thread (main))

;; (dotimes (i 10 nil)
;;   (change *line1*)
;;   (sleep 0.1))
(dotimes (i 10 nil)
  (transform-line #'- *line1* (list 32 13) 1)
  (sleep 0.2))

;;(sdl-quit)
