/* CPython stable C API used by the pinned CycloneDDS binding. All calls
 * originate in the compiled application. There is no source evaluator.
 * The interpreter owns one process, with the GIL held through each call.
 * Never unload it while a DDS callback or an external object can survive. */
#include <moonbit.h>
#include <dlfcn.h>
#include <stddef.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
typedef struct _object Py;
typedef ptrdiff_t Size;
typedef struct { const char *name; Py *(*invoke)(Py *,Py *); int flags; const char *doc; } Method;
typedef struct { Py *item; } Ref;
#define SYMBOLS(F) \
 F(void, _Initialize, (void)) \
 F(wchar_t *, _DecodeLocale, (const char *,size_t *)) \
 F(void, _SetProgramName, (const wchar_t *)) \
 F(void, _IncRef, (Py *)) \
 F(void, _DecRef, (Py *)) \
 F(Py *, Import_ImportModule, (const char *)) \
 F(Py *, Unicode_FromStringAndSize,(const char *, Size)) \
 F(Py *, Bytes_FromStringAndSize,(const char *, Size)) \
 F(Py *, Long_FromLongLong,(long long)) \
 F(Py *, Float_FromDouble,(double)) \
 F(Py *, Bool_FromLong,(long)) \
 F(Py *, Object_Str,(Py *)) \
 F(Py *, Object_Type,(Py *)) \
 F(Py *, Object_GetAttrString,(Py *, const char *)) \
 F(int, Object_SetAttrString,(Py *,const char *,Py *)) \
 F(Py *, Object_GetItem,(Py *, Py *)) \
 F(int, Object_SetItem,(Py *,Py *,Py *)) \
 F(Py *, Object_Call,(Py *,Py *,Py *)) \
 F(int, Object_IsTrue,(Py *)) \
 F(Py *, Object_GetIter,(Py *)) \
 F(Py *, Iter_Next,(Py *)) \
 F(Py *, Slice_New,(Py *,Py *,Py *)) \
 F(Py *, Tuple_New,(Size)) \
 F(int, Tuple_SetItem,(Py *,Size,Py *)) \
 F(Py *, List_New,(Size)) \
 F(int, List_SetItem,(Py *,Size,Py *)) \
 F(Py *, Dict_New,(void)) \
 F(int, Dict_SetItemString,(Py *,const char *,Py *)) \
 F(const char *, Unicode_AsUTF8AndSize,(Py *,Size *)) \
 F(Py *, Err_Occurred,(void)) \
 F(void, Err_Fetch,(Py **,Py **,Py **)) \
 F(void, Err_NormalizeException,(Py **,Py **,Py **)) \
 F(void, Err_SetObject,(Py *,Py *)) \
 F(void, Err_Print,(void)) \
 F(Py *, Capsule_New,(void *,const char *,void (*)(Py *))) \
 F(void *, Capsule_GetPointer,(Py *,const char *)) \
 F(Py *, CFunction_NewEx,(Method *,Py *,Py *))
#define DECL(ret, name, args) static ret (*p##name) args;
SYMBOLS(DECL)
static Py *nothing;
MOONBIT_FFI_EXPORT int e1_init(moonbit_bytes_t path,moonbit_bytes_t program) {
  if(nothing) return 1;
  void *lib=dlopen((const char*)path,RTLD_NOW|RTLD_GLOBAL);
  if(!lib){fprintf(stderr,"E1 dependency: %s\n",dlerror());return 0;}
#define LOAD(ret,name,args) p##name=(ret (*) args)dlsym(lib,"Py" #name); if(!p##name){fprintf(stderr,"Missing Py%s\n",#name);return 0;}
  SYMBOLS(LOAD)
  nothing=(Py *)dlsym(lib,"_Py_NoneStruct");
  if(!nothing) return 0;
  if(program[0]) {
    wchar_t *full=p_DecodeLocale((const char *)program,NULL);
    if(!full) return 0;
    p_SetProgramName(full); /* CPython retains this through process exit. */
  }
  p_Initialize();
  return 1;
}
static void release(void *ref){Py *obj=((Ref*)ref)->item;if(obj) p_DecRef(obj);}
static Ref *own(Py *obj){
  Ref *val=(Ref *)moonbit_make_external_object(release,sizeof(Ref));
  val->item=obj;return val;
}
static Ref *retain(Py *obj){p_IncRef(obj);return own(obj);}
#define API MOONBIT_FFI_EXPORT
API Ref *e1_none(void){return retain(nothing);}
API Ref *e1_import(moonbit_bytes_t name){return own(pImport_ImportModule((const char*)name));}
API Ref *e1_text(moonbit_bytes_t s){return own(pUnicode_FromStringAndSize((const char*)s,Moonbit_array_length(s)));}
API Ref *e1_bytes(moonbit_bytes_t s){return own(pBytes_FromStringAndSize((const char*)s,Moonbit_array_length(s)));}
API Ref *e1_i64(int64_t n){return own(pLong_FromLongLong(n));}
API Ref *e1_f64(double n){return own(pFloat_FromDouble(n));}
API Ref *e1_bool(int n){return own(pBool_FromLong(n));}
API Ref *e1_attr(Ref *r,moonbit_bytes_t key){return own(pObject_GetAttrString(r->item,(const char*)key));}
API int e1_set_attr(Ref *r,moonbit_bytes_t key,Ref *v){return pObject_SetAttrString(r->item,(const char*)key,v->item);}
API Ref *e1_get(Ref *r,Ref *key){return own(pObject_GetItem(r->item,key->item));}
API int e1_put(Ref *r,Ref *key,Ref *v){return pObject_SetItem(r->item,key->item,v->item);}
API Ref *e1_slice(Ref *a,Ref *b,Ref *c){return own(pSlice_New(a->item,b->item,c->item));}
API int e1_same(Ref *x,Ref *y){return x->item==y->item;}
API int e1_truth(Ref *x){return pObject_IsTrue(x->item);}
API int e1_valid(Ref *x){return x->item!=NULL;}
API int e1_error_pending(void){return pErr_Occurred()!=NULL;}
API Ref *e1_iter(Ref *r){return own(pObject_GetIter(r->item));}
API Ref *e1_next(Ref *r){return own(pIter_Next(r->item));}
API Ref *e1_dict(void){return own(pDict_New());}
API Ref *e1_seq(Ref **items,int tuple) {
  int count=Moonbit_array_length(items);
  Py *o=tuple?pTuple_New(count):pList_New(count);
  if(!o)return own(NULL);
  for(int i=0;i<count;i++){
    Py *value=items[i]->item;p_IncRef(value);
    int rc=tuple?pTuple_SetItem(o,i,value):pList_SetItem(o,i,value);
    if(rc<0){p_DecRef(o);return own(NULL);}
  }
  return own(o);
}
API Ref *e1_call(Ref *fn,Ref *args,Ref *kwargs){
  Py *kw=kwargs->item==nothing?NULL:kwargs->item;
  return own(pObject_Call(fn->item,args->item,kw));
}
API Ref *e1_exception(void){
  Py *t=NULL,*e=NULL,*tb=NULL;pErr_Fetch(&t,&e,&tb);
  if(!t)return retain(nothing);
  pErr_NormalizeException(&t,&e,&tb);
  p_DecRef(t);if(tb)p_DecRef(tb);
  return e?own(e):retain(nothing);
}
API Ref *e1_propagate(Ref *exc){
  Py *type=pObject_Type(exc->item);
  pErr_SetObject(type,exc->item);p_DecRef(type);return own(NULL);
}
API void e1_print_exception(Ref *exc){
  Ref *r=e1_propagate(exc);moonbit_decref(r);pErr_Print();
}
API moonbit_bytes_t e1_str(Ref *r) {
  Py *s=pObject_Str(r->item);
  Size len=0;const char *data=s?pUnicode_AsUTF8AndSize(s,&len):NULL;
  moonbit_bytes_t out=moonbit_make_bytes((int32_t)len,0);
  if(data)memcpy(out,data,(size_t)len);
  if(s)p_DecRef(s);
  return out;
}
typedef Ref *(*Trampoline)(void *,Ref *,Ref *);
typedef struct {Trampoline apply;void *closure;} Callback;
static void close_callback(Py *cap) {
  Callback *cb=(Callback*)pCapsule_GetPointer(cap,"e1.callback");
  if(cb){moonbit_decref(cb->closure);free(cb);}
}
static Py *dispatch(Py *cap,Py *args,Py *kw) {
  Callback *cb=(Callback*)pCapsule_GetPointer(cap,"e1.callback");
  if(!cb)return NULL;
  moonbit_incref(cb->closure);
  Ref *result=cb->apply(cb->closure,retain(args),kw?retain(kw):e1_none());
  Py *out=result->item;if(out)p_IncRef(out);
  moonbit_decref(result);
  return out;
}
API Ref *e1_callback(Trampoline apply,void *closure) {
  static Method method={"native_e1",(Py *(*)(Py *,Py *))dispatch,3,NULL};
  Callback* cb=malloc(sizeof(*cb));
  if(!cb){moonbit_decref(closure);return own(NULL);}
  cb->apply=apply;cb->closure=closure;
  Py *cap=pCapsule_New(cb,"e1.callback",close_callback);
  if(!cap){moonbit_decref(closure);free(cb);return own(NULL);}
  Py *fn=pCFunction_NewEx(&method,cap,NULL);p_DecRef(cap);return own(fn);
}
