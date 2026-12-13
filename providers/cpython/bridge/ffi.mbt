///|
/// Opaque, reference-counted borrowed or owned CPython objects at the ABI boundary.
pub type V

///|
#borrow(path, program)
extern "c" fn ffi_init(path : Bytes, program : Bytes) -> Bool = "e1_init"

///|
extern "c" fn ffi_none() -> V = "e1_none"

///|
#borrow(name)
extern "c" fn ffi_import(name : Bytes) -> V = "e1_import"

///|
#borrow(s)
extern "c" fn ffi_text(s : Bytes) -> V = "e1_text"

///|
#borrow(s)
extern "c" fn ffi_bytes(s : Bytes) -> V = "e1_bytes"

///|
extern "c" fn ffi_i64(n : Int64) -> V = "e1_i64"

///|
extern "c" fn ffi_f64(n : Double) -> V = "e1_f64"

///|
extern "c" fn ffi_bool(n : Bool) -> V = "e1_bool"

///|
#borrow(r, key)
extern "c" fn ffi_attr(r : V, key : Bytes) -> V = "e1_attr"

///|
#borrow(r, key, val)
extern "c" fn ffi_set_attr(r : V, key : Bytes, val : V) -> Int32 = "e1_set_attr"

///|
#borrow(r, key)
extern "c" fn ffi_get(r : V, key : V) -> V = "e1_get"

///|
#borrow(r, key, val)
extern "c" fn ffi_put(r : V, key : V, val : V) -> Int32 = "e1_put"

///|
#borrow(a, b, c)
extern "c" fn ffi_slice(a : V, b : V, c : V) -> V = "e1_slice"

///|
#borrow(a, b)
extern "c" fn ffi_same(a : V, b : V) -> Bool = "e1_same"

///|
#borrow(r)
extern "c" fn ffi_truth(r : V) -> Int32 = "e1_truth"

///|
#borrow(r)
extern "c" fn ffi_valid(r : V) -> Bool = "e1_valid"

///|
extern "c" fn ffi_error_pending() -> Bool = "e1_error_pending"

///|
#borrow(r)
extern "c" fn ffi_iter(r : V) -> V = "e1_iter"

///|
#borrow(r)
extern "c" fn ffi_next(r : V) -> V = "e1_next"

///|
extern "c" fn ffi_dict() -> V = "e1_dict"

///|
#borrow(items)
extern "c" fn ffi_seq(items : FixedArray[V], as_tuple : Bool) -> V = "e1_seq"

///|
#borrow(f, args, kwargs)
extern "c" fn ffi_call(f : V, args : V, kwargs : V) -> V = "e1_call"

///|
extern "c" fn ffi_exception() -> V = "e1_exception"

///|
#borrow(error)
extern "c" fn ffi_propagate(error : V) -> V = "e1_propagate"

///|
#borrow(exc)
extern "c" fn ffi_print_exception(exc : V) -> Unit = "e1_print_exception"

///|
#borrow(r)
extern "c" fn ffi_str(r : V) -> Bytes = "e1_str"

///|
#owned(callback)
extern "c" fn ffi_callback(
  trampoline : FuncRef[((V, V) -> V, V, V) -> V],
  callback : (V, V) -> V,
) -> V = "e1_callback"
