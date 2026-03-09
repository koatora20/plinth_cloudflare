import { Ok, Error, Some, None, toBitArray } from "./gleam.mjs";
import { KvKey, ListResult, ListOptions, PutOptions } from "./plinth/cloudflare/kv.mjs";

export async function get(namespace, key) {
  try {
    const value = await namespace.get(key);
    if (value === null) {
      return new Error(undefined);
    }
    return new Ok(value);
  } catch (e) {
    return new Error(undefined);
  }
}

export async function get_bytes(namespace, key) {
  try {
    const value = await namespace.get(key, "arrayBuffer");
    if (value === null) {
      return new Error(undefined);
    }
    return new Ok(toBitArray(new Uint8Array(value)));
  } catch (e) {
    return new Error(undefined);
  }
}

export async function put(namespace, key, value, options) {
  try {
    const opts = build_put_options(options);
    await namespace.put(key, value, opts);
    return new Ok(undefined);
  } catch (e) {
    return new Error(e.message || String(e));
  }
}

export async function put_bytes(namespace, key, value, options) {
  try {
    const opts = build_put_options(options);
    await namespace.put(key, value.buffer, opts);
    return new Ok(undefined);
  } catch (e) {
    return new Error(e.message || String(e));
  }
}

export async function delete_key(namespace, key) {
  try {
    await namespace.delete(key);
    return new Ok(undefined);
  } catch (e) {
    return new Error(e.message || String(e));
  }
}

export async function list(namespace, options) {
  try {
    const opts = {};
    if (options.prefix instanceof Some) {
      opts.prefix = options.prefix[0];
    }
    if (options.limit instanceof Some) {
      opts.limit = options.limit[0];
    }
    if (options.cursor instanceof Some) {
      opts.cursor = options.cursor[0];
    }
    const result = await namespace.list(opts);
    const keys = result.keys.map(k =>
      new KvKey(k.name, k.expiration !== undefined ? new Some(k.expiration) : new None())
    );
    const cursor = result.cursor ? new Some(result.cursor) : new None();
    return new Ok(new ListResult(keys, result.list_complete, cursor));
  } catch (e) {
    return new Error(e.message || String(e));
  }
}

function build_put_options(options) {
  const opts = {};
  if (options.expiration_ttl instanceof Some) {
    opts.expirationTtl = options.expiration_ttl[0];
  }
  if (options.expiration instanceof Some) {
    opts.expiration = options.expiration[0];
  }
  return Object.keys(opts).length > 0 ? opts : undefined;
}
