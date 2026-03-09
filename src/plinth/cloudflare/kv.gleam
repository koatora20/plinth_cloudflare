import gleam/javascript/promise.{type Promise}
import gleam/option.{type Option, None}

pub opaque type Namespace {
  Namespace
}

pub type KvKey {
  KvKey(name: String, expiration: Option(Int))
}

pub type ListResult {
  ListResult(keys: List(KvKey), list_complete: Bool, cursor: Option(String))
}

pub type ListOptions {
  ListOptions(prefix: Option(String), limit: Option(Int), cursor: Option(String))
}

pub fn list_options() {
  ListOptions(prefix: None, limit: None, cursor: None)
}

pub type PutOptions {
  PutOptions(expiration_ttl: Option(Int), expiration: Option(Int))
}

pub fn put_options() {
  PutOptions(expiration_ttl: None, expiration: None)
}

@external(javascript, "../../plinth_cloudflare_kv_ffi.mjs", "get")
pub fn get(namespace: Namespace, key: String) -> Promise(Result(String, Nil))

@external(javascript, "../../plinth_cloudflare_kv_ffi.mjs", "get_bytes")
pub fn get_bytes(
  namespace: Namespace,
  key: String,
) -> Promise(Result(BitArray, Nil))

@external(javascript, "../../plinth_cloudflare_kv_ffi.mjs", "put")
fn do_put(
  namespace: Namespace,
  key: String,
  value: String,
  options: PutOptions,
) -> Promise(Result(Nil, String))

pub fn put(
  namespace: Namespace,
  key: String,
  value: String,
  options: PutOptions,
) -> Promise(Result(Nil, String)) {
  do_put(namespace, key, value, options)
}

@external(javascript, "../../plinth_cloudflare_kv_ffi.mjs", "put_bytes")
fn do_put_bytes(
  namespace: Namespace,
  key: String,
  value: BitArray,
  options: PutOptions,
) -> Promise(Result(Nil, String))

pub fn put_bytes(
  namespace: Namespace,
  key: String,
  value: BitArray,
  options: PutOptions,
) -> Promise(Result(Nil, String)) {
  do_put_bytes(namespace, key, value, options)
}

@external(javascript, "../../plinth_cloudflare_kv_ffi.mjs", "delete_key")
pub fn delete(namespace: Namespace, key: String) -> Promise(Result(Nil, String))

@external(javascript, "../../plinth_cloudflare_kv_ffi.mjs", "list")
fn do_list(
  namespace: Namespace,
  options: ListOptions,
) -> Promise(Result(ListResult, String))

pub fn list(
  namespace: Namespace,
  options: ListOptions,
) -> Promise(Result(ListResult, String)) {
  do_list(namespace, options)
}
