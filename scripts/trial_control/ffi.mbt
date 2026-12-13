///|
/// Opaque, reference-counted borrowed or owned CPython objects at the ABI boundary.
priv type V

///|
#borrow(path, program)
extern "c" fn ffi_init(path : Bytes, program : Bytes) -> Bool = "mrtrial_init"

///|
extern "c" fn ffi_none() -> V = "mrtrial_none"

///|
#borrow(name)
extern "c" fn ffi_import(name : Bytes) -> V = "mrtrial_import"

///|
#borrow(s)
extern "c" fn ffi_text(s : Bytes) -> V = "mrtrial_text"

///|
extern "c" fn ffi_i64(n : Int64) -> V = "mrtrial_i64"

///|
extern "c" fn ffi_f64(n : Double) -> V = "mrtrial_f64"

///|
extern "c" fn ffi_bool(n : Bool) -> V = "mrtrial_bool"

///|
#borrow(r, key)
extern "c" fn ffi_attr(r : V, key : Bytes) -> V = "mrtrial_attr"

///|
#borrow(r, key, val)
extern "c" fn ffi_set_attr(r : V, key : Bytes, val : V) -> Int32 = "mrtrial_set_attr"

///|
#borrow(r, key)
extern "c" fn ffi_get(r : V, key : V) -> V = "mrtrial_get"

///|
#borrow(r, key, val)
extern "c" fn ffi_put(r : V, key : V, val : V) -> Int32 = "mrtrial_put"

///|
#borrow(a, b, c)
extern "c" fn ffi_slice(a : V, b : V, c : V) -> V = "mrtrial_slice"

///|
#borrow(r)
extern "c" fn ffi_truth(r : V) -> Int32 = "mrtrial_truth"

///|
#borrow(r)
extern "c" fn ffi_valid(r : V) -> Bool = "mrtrial_valid"

///|
extern "c" fn ffi_dict() -> V = "mrtrial_dict"

///|
#borrow(items)
extern "c" fn ffi_seq(items : FixedArray[V], as_tuple : Bool) -> V = "mrtrial_seq"

///|
#borrow(f, args, kwargs)
extern "c" fn ffi_call(f : V, args : V, kwargs : V) -> V = "mrtrial_call"

///|
extern "c" fn ffi_fail() -> Unit = "mrtrial_fail"

///|
#borrow(r)
extern "c" fn ffi_long(r : V) -> Int64 = "mrtrial_long"

///|
#borrow(r)
extern "c" fn ffi_str(r : V) -> Bytes = "mrtrial_str"

///|
#owned(callback)
extern "c" fn ffi_callback(
  trampoline : FuncRef[((V, V) -> V, V, V) -> V],
  callback : (V, V) -> V,
) -> V = "mrtrial_callback"
