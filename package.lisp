;;carrega o sistema que vai fazer a interface
(asdf:load-system "cffi")

;;define um pacote que vai cuidar do namespace
(defpackage :my-cffi
  (:use :common-lisp :cffi))

;;usa o name space
(in-package :my-cffi)

;;espeficica o arquivo ou library que vai ser utilizado
(define-foreign-library libcurl
  (t (:default "libcurl")))

;;acho que é só o final do argumente de cima
(use-foreign-library libcurl)



;;; CURLcode curl_global_init(long flags);
;; define um tipo que vai receber o retorno da função importada
(defctype curl-code :int)
;; define uma função lisp a partir de uma função C
(defcfun ("curl_global_init" curl_global_init) curl-code
  (flags :long))
(curl_global_init 0)


;;; CURL *curl_easy_init( );
;;; void curl_easy_cleanup(CURL *handle);
(defcfun "curl_easy_init" :pointer)
(defcfun "curl_easy_cleanup" :void
  (easy-handle :pointer))

(defparameter *easy-handle* (curl-easy-init))
(eval *easy-handle*)
