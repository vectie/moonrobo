// _build/js/release/build/bridge/bridge.js
var $reinterpret_view = new DataView(new ArrayBuffer(8));
function $i64_reinterpret_f64(a) {
  $reinterpret_view.setBigUint64(0, BigInt.asUintN(64, a), false);
  return $reinterpret_view.getFloat64(0, false);
}
function $make_array_len_and_init(a, b) {
  const arr = new Array(a);
  arr.fill(b);
  return arr;
}
function $oob() {
  throw new Error("Index out of bounds");
}
var _M0FPB18double__max__value = $i64_reinterpret_f64(9218868437227405311n);
var _M0FPB18double__min__value = $i64_reinterpret_f64(18442240474082181119n);
function _M0FPC14math3tan(_tmp) {
  return Math.tan(_tmp);
}
function _M0FP26vectie8moonrend8multiply(a, b, out) {
  if (a.length === 16 && (b.length === 16 && out.length === 16)) {
    const result = a === out || b === out ? $make_array_len_and_init(16, 0) : out;
    let _tmp = 0;
    while (true) {
      const j = _tmp;
      if (j < 4) {
        const k = Math.imul(j, 4) | 0;
        let _tmp$2 = 0;
        while (true) {
          const i = _tmp$2;
          if (i < 4) {
            const _tmp$3 = k + i | 0;
            const _tmp$4 = (i >>> 0 < a.length ? a[i] : $oob()) * (k >>> 0 < b.length ? b[k] : $oob());
            const _tmp$5 = 4 + i | 0;
            const _tmp$6 = _tmp$5 >>> 0 < a.length ? a[_tmp$5] : $oob();
            const _tmp$7 = k + 1 | 0;
            const _tmp$8 = _tmp$4 + _tmp$6 * (_tmp$7 >>> 0 < b.length ? b[_tmp$7] : $oob());
            const _tmp$9 = 8 + i | 0;
            const _tmp$10 = _tmp$9 >>> 0 < a.length ? a[_tmp$9] : $oob();
            const _tmp$11 = k + 2 | 0;
            const _tmp$12 = _tmp$8 + _tmp$10 * (_tmp$11 >>> 0 < b.length ? b[_tmp$11] : $oob());
            const _tmp$13 = 12 + i | 0;
            const _tmp$14 = _tmp$13 >>> 0 < a.length ? a[_tmp$13] : $oob();
            const _tmp$15 = k + 3 | 0;
            if (_tmp$3 >>> 0 < result.length) {
              result[_tmp$3] = _tmp$12 + _tmp$14 * (_tmp$15 >>> 0 < b.length ? b[_tmp$15] : $oob());
            } else {
              $oob();
            }
            _tmp$2 = i + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _tmp = j + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    if (!(result === out)) {
      let _tmp$2 = 0;
      while (true) {
        const i = _tmp$2;
        if (i < 16) {
          if (i >>> 0 < out.length) {
            out[i] = i >>> 0 < result.length ? result[i] : $oob();
          } else {
            $oob();
          }
          _tmp$2 = i + 1 | 0;
          continue;
        } else {
          return;
        }
      }
    } else {
      return;
    }
  } else {
    return;
  }
}
function _M0FP26vectie8moonrend7compose(x, y, z, w, sx, sy, sz, tx, ty, tz, m) {
  if (m.length === 16) {
    if (0 >>> 0 < m.length) {
      m[0] = sx * (1 - 2 * (y * y + z * z));
    } else {
      $oob();
    }
    if (1 >>> 0 < m.length) {
      m[1] = sx * 2 * (x * y + w * z);
    } else {
      $oob();
    }
    if (2 >>> 0 < m.length) {
      m[2] = sx * 2 * (x * z - w * y);
    } else {
      $oob();
    }
    if (3 >>> 0 < m.length) {
      m[3] = 0;
    } else {
      $oob();
    }
    if (4 >>> 0 < m.length) {
      m[4] = sy * 2 * (x * y - w * z);
    } else {
      $oob();
    }
    if (5 >>> 0 < m.length) {
      m[5] = sy * (1 - 2 * (x * x + z * z));
    } else {
      $oob();
    }
    if (6 >>> 0 < m.length) {
      m[6] = sy * 2 * (y * z + w * x);
    } else {
      $oob();
    }
    if (7 >>> 0 < m.length) {
      m[7] = 0;
    } else {
      $oob();
    }
    if (8 >>> 0 < m.length) {
      m[8] = sz * 2 * (x * z + w * y);
    } else {
      $oob();
    }
    if (9 >>> 0 < m.length) {
      m[9] = sz * 2 * (y * z - w * x);
    } else {
      $oob();
    }
    if (10 >>> 0 < m.length) {
      m[10] = sz * (1 - 2 * (x * x + y * y));
    } else {
      $oob();
    }
    if (11 >>> 0 < m.length) {
      m[11] = 0;
    } else {
      $oob();
    }
    if (12 >>> 0 < m.length) {
      m[12] = tx;
    } else {
      $oob();
    }
    if (13 >>> 0 < m.length) {
      m[13] = ty;
    } else {
      $oob();
    }
    if (14 >>> 0 < m.length) {
      m[14] = tz;
    } else {
      $oob();
    }
    if (15 >>> 0 < m.length) {
      m[15] = 1;
    } else {
      $oob();
    }
    return;
  } else {
    return;
  }
}
function _M0FP26vectie8moonrend11perspective(fov, aspect, near, far) {
  let _tmp;
  if (fov > 0) {
    let _tmp$2;
    if (fov < 3.141592653589793) {
      let _tmp$3;
      if (aspect > 0) {
        let _tmp$4;
        if (near > 0) {
          let _tmp$5;
          if (far > near) {
            const _p = aspect + far;
            _tmp$5 = _p >= _M0FPB18double__min__value && _p <= _M0FPB18double__max__value;
          } else {
            _tmp$5 = false;
          }
          _tmp$4 = _tmp$5;
        } else {
          _tmp$4 = false;
        }
        _tmp$3 = _tmp$4;
      } else {
        _tmp$3 = false;
      }
      _tmp$2 = _tmp$3;
    } else {
      _tmp$2 = false;
    }
    _tmp = _tmp$2;
  } else {
    _tmp = false;
  }
  if (_tmp) {
    const k = 1 / _M0FPC14math3tan(fov * 0.5);
    const depth = near - far;
    return [k / aspect, 0, 0, 0, 0, k, 0, 0, 0, 0, (far + near) / depth, -1, 0, 0, 2 * near * (far / depth), 0];
  } else {
    return [];
  }
}
function _M0FP26vectie8moonrend7project(m, x, y, z) {
  if (m.length === 16) {
    const w = (3 >>> 0 < m.length ? m[3] : $oob()) * x + (7 >>> 0 < m.length ? m[7] : $oob()) * y + (11 >>> 0 < m.length ? m[11] : $oob()) * z + (15 >>> 0 < m.length ? m[15] : $oob());
    if (w === 0 || !(w >= _M0FPB18double__min__value && w <= _M0FPB18double__max__value)) {
      return [];
    }
    return [((0 >>> 0 < m.length ? m[0] : $oob()) * x + (4 >>> 0 < m.length ? m[4] : $oob()) * y + (8 >>> 0 < m.length ? m[8] : $oob()) * z + (12 >>> 0 < m.length ? m[12] : $oob())) / w, ((1 >>> 0 < m.length ? m[1] : $oob()) * x + (5 >>> 0 < m.length ? m[5] : $oob()) * y + (9 >>> 0 < m.length ? m[9] : $oob()) * z + (13 >>> 0 < m.length ? m[13] : $oob())) / w, ((2 >>> 0 < m.length ? m[2] : $oob()) * x + (6 >>> 0 < m.length ? m[6] : $oob()) * y + (10 >>> 0 < m.length ? m[10] : $oob()) * z + (14 >>> 0 < m.length ? m[14] : $oob())) / w, w];
  } else {
    return [];
  }
}
function _M0FP26vectie8moonrend6invert(src, out) {
  if (src.length === 16 && out.length === 16) {
    const a = $make_array_len_and_init(32, 0);
    let _tmp = 0;
    while (true) {
      const i = _tmp;
      if (i < 16) {
        if (i >>> 0 < a.length) {
          a[i] = i >>> 0 < src.length ? src[i] : $oob();
        } else {
          $oob();
        }
        _tmp = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    let _tmp$2 = 0;
    while (true) {
      const i = _tmp$2;
      if (i < 4) {
        const _tmp$32 = 16 + (Math.imul(i, 5) | 0) | 0;
        if (_tmp$32 >>> 0 < a.length) {
          a[_tmp$32] = 1;
        } else {
          $oob();
        }
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    let _tmp$3 = 0;
    while (true) {
      const col = _tmp$3;
      if (col < 4) {
        let pivot = col;
        const _bind = col + 1 | 0;
        let _tmp$42 = _bind;
        while (true) {
          const j = _tmp$42;
          if (j < 4) {
            const _tmp$53 = (Math.imul(col, 4) | 0) + j | 0;
            const _tmp$62 = Math.abs(_tmp$53 >>> 0 < a.length ? a[_tmp$53] : $oob());
            const _tmp$72 = (Math.imul(col, 4) | 0) + pivot | 0;
            if (_tmp$62 > Math.abs(_tmp$72 >>> 0 < a.length ? a[_tmp$72] : $oob())) {
              pivot = j;
            }
            _tmp$42 = j + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        const _tmp$52 = (Math.imul(col, 4) | 0) + pivot | 0;
        const scale = _tmp$52 >>> 0 < a.length ? a[_tmp$52] : $oob();
        if (scale === 0 || !(scale >= _M0FPB18double__min__value && scale <= _M0FPB18double__max__value)) {
          return false;
        }
        let _tmp$6 = 0;
        while (true) {
          const i = _tmp$6;
          if (i < 8) {
            const k = Math.imul(i, 4) | 0;
            const _tmp$72 = k + pivot | 0;
            const v = _tmp$72 >>> 0 < a.length ? a[_tmp$72] : $oob();
            const _tmp$8 = k + pivot | 0;
            const _tmp$9 = k + col | 0;
            if (_tmp$8 >>> 0 < a.length) {
              a[_tmp$8] = _tmp$9 >>> 0 < a.length ? a[_tmp$9] : $oob();
            } else {
              $oob();
            }
            const _tmp$10 = k + col | 0;
            if (_tmp$10 >>> 0 < a.length) {
              a[_tmp$10] = v / scale;
            } else {
              $oob();
            }
            _tmp$6 = i + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        let _tmp$7 = 0;
        while (true) {
          const j = _tmp$7;
          if (j < 4) {
            _L: {
              if (j === col) {
                break _L;
              }
              const _tmp$8 = (Math.imul(col, 4) | 0) + j | 0;
              const factor = _tmp$8 >>> 0 < a.length ? a[_tmp$8] : $oob();
              let _tmp$9 = 0;
              while (true) {
                const i = _tmp$9;
                if (i < 8) {
                  const _index_2 = (Math.imul(i, 4) | 0) + j | 0;
                  const _tmp$10 = _index_2 >>> 0 < a.length ? a[_index_2] : $oob();
                  const _tmp$11 = (Math.imul(i, 4) | 0) + col | 0;
                  if (_index_2 >>> 0 < a.length) {
                    a[_index_2] = _tmp$10 - factor * (_tmp$11 >>> 0 < a.length ? a[_tmp$11] : $oob());
                  } else {
                    $oob();
                  }
                  _tmp$9 = i + 1 | 0;
                  continue;
                } else {
                  break;
                }
              }
              break _L;
            }
            _tmp$7 = j + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _tmp$3 = col + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    let _tmp$4 = 0;
    while (true) {
      const i = _tmp$4;
      if (i < 16) {
        const _tmp$52 = i + 16 | 0;
        const _p = _tmp$52 >>> 0 < a.length ? a[_tmp$52] : $oob();
        if (!(_p >= _M0FPB18double__min__value && _p <= _M0FPB18double__max__value)) {
          return false;
        }
        _tmp$4 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    let _tmp$5 = 0;
    while (true) {
      const i = _tmp$5;
      if (i < 16) {
        const _tmp$6 = i + 16 | 0;
        if (i >>> 0 < out.length) {
          out[i] = _tmp$6 >>> 0 < a.length ? a[_tmp$6] : $oob();
        } else {
          $oob();
        }
        _tmp$5 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return true;
  } else {
    return false;
  }
}
function _M0FP26vectie8moonrend7normals(p, indices, out) {
  const indexed = indices.length !== 0;
  const count = indexed ? indices.length : p.length / 3 | 0;
  if (out.length === p.length && ((p.length % 3 | 0) === 0 && (count % 3 | 0) === 0)) {
    const _bind = indices.length;
    let _tmp = 0;
    while (true) {
      const _ = _tmp;
      if (_ < _bind) {
        const index = indices[_];
        if (index < 0 || index >= (p.length / 3 | 0)) {
          return false;
        }
        _tmp = _ + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const _bind$2 = p.length;
    let _tmp$2 = 0;
    while (true) {
      const i = _tmp$2;
      if (i < _bind$2) {
        if (i >>> 0 < out.length) {
          out[i] = 0;
        } else {
          $oob();
        }
        _tmp$2 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const _bind$3 = count / 3 | 0;
    let _tmp$3 = 0;
    while (true) {
      const i = _tmp$3;
      if (i < _bind$3) {
        let a;
        if (indexed) {
          const _tmp$43 = Math.imul(3, i) | 0;
          a = Math.imul(_tmp$43 >>> 0 < indices.length ? indices[_tmp$43] : $oob(), 3) | 0;
        } else {
          a = Math.imul(i, 9) | 0;
        }
        let b;
        if (indexed) {
          const _tmp$43 = (Math.imul(3, i) | 0) + 1 | 0;
          b = Math.imul(_tmp$43 >>> 0 < indices.length ? indices[_tmp$43] : $oob(), 3) | 0;
        } else {
          b = a + 3 | 0;
        }
        let c;
        if (indexed) {
          const _tmp$43 = (Math.imul(3, i) | 0) + 2 | 0;
          c = Math.imul(_tmp$43 >>> 0 < indices.length ? indices[_tmp$43] : $oob(), 3) | 0;
        } else {
          c = a + 6 | 0;
        }
        const ux = (b >>> 0 < p.length ? p[b] : $oob()) - (a >>> 0 < p.length ? p[a] : $oob());
        const _tmp$42 = b + 1 | 0;
        const _tmp$5 = _tmp$42 >>> 0 < p.length ? p[_tmp$42] : $oob();
        const _tmp$6 = a + 1 | 0;
        const uy = _tmp$5 - (_tmp$6 >>> 0 < p.length ? p[_tmp$6] : $oob());
        const _tmp$7 = b + 2 | 0;
        const _tmp$8 = _tmp$7 >>> 0 < p.length ? p[_tmp$7] : $oob();
        const _tmp$9 = a + 2 | 0;
        const uz = _tmp$8 - (_tmp$9 >>> 0 < p.length ? p[_tmp$9] : $oob());
        const vx = (c >>> 0 < p.length ? p[c] : $oob()) - (a >>> 0 < p.length ? p[a] : $oob());
        const _tmp$10 = c + 1 | 0;
        const _tmp$11 = _tmp$10 >>> 0 < p.length ? p[_tmp$10] : $oob();
        const _tmp$12 = a + 1 | 0;
        const vy = _tmp$11 - (_tmp$12 >>> 0 < p.length ? p[_tmp$12] : $oob());
        const _tmp$13 = c + 2 | 0;
        const _tmp$14 = _tmp$13 >>> 0 < p.length ? p[_tmp$13] : $oob();
        const _tmp$15 = a + 2 | 0;
        const vz = _tmp$14 - (_tmp$15 >>> 0 < p.length ? p[_tmp$15] : $oob());
        const x = uy * vz - uz * vy;
        const y = uz * vx - ux * vz;
        const z = ux * vy - uy * vx;
        let _tmp$16 = 0;
        while (true) {
          const j = _tmp$16;
          if (j < 3) {
            let k;
            switch (j) {
              case 0: {
                k = a;
                break;
              }
              case 1: {
                k = b;
                break;
              }
              default: {
                k = c;
              }
            }
            if (k >>> 0 < out.length) {
              out[k] = (k >>> 0 < out.length ? out[k] : $oob()) + x;
            } else {
              $oob();
            }
            const _index_6 = k + 1 | 0;
            if (_index_6 >>> 0 < out.length) {
              out[_index_6] = (_index_6 >>> 0 < out.length ? out[_index_6] : $oob()) + y;
            } else {
              $oob();
            }
            const _index_8 = k + 2 | 0;
            if (_index_8 >>> 0 < out.length) {
              out[_index_8] = (_index_8 >>> 0 < out.length ? out[_index_8] : $oob()) + z;
            } else {
              $oob();
            }
            _tmp$16 = j + 1 | 0;
            continue;
          } else {
            break;
          }
        }
        _tmp$3 = i + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    const _bind$4 = p.length / 3 | 0;
    let _tmp$4 = 0;
    while (true) {
      const j = _tmp$4;
      if (j < _bind$4) {
        const i = Math.imul(j, 3) | 0;
        const x = i >>> 0 < out.length ? out[i] : $oob();
        const _tmp$5 = i + 1 | 0;
        const y = _tmp$5 >>> 0 < out.length ? out[_tmp$5] : $oob();
        const _tmp$6 = i + 2 | 0;
        const z = _tmp$6 >>> 0 < out.length ? out[_tmp$6] : $oob();
        const len = Math.sqrt(x * x + y * y + z * z);
        if (len > 0) {
          if (i >>> 0 < out.length) {
            out[i] = x / len;
          } else {
            $oob();
          }
          const _tmp$7 = i + 1 | 0;
          if (_tmp$7 >>> 0 < out.length) {
            out[_tmp$7] = y / len;
          } else {
            $oob();
          }
          const _tmp$8 = i + 2 | 0;
          if (_tmp$8 >>> 0 < out.length) {
            out[_tmp$8] = z / len;
          } else {
            $oob();
          }
        }
        _tmp$4 = j + 1 | 0;
        continue;
      } else {
        break;
      }
    }
    return true;
  } else {
    return false;
  }
}
function _M0FP26vectie8moonrend9intersect(p, indices, origin, direction) {
  if (origin.length === 3 && (direction.length === 3 && (p.length % 3 | 0) === 0)) {
    const indexed = indices.length > 0;
    const count = indexed ? indices.length : p.length / 3 | 0;
    if ((count % 3 | 0) === 0) {
      let nearest = -1;
      let result = [];
      const dx = 0 >>> 0 < direction.length ? direction[0] : $oob();
      const dy = 1 >>> 0 < direction.length ? direction[1] : $oob();
      const dz = 2 >>> 0 < direction.length ? direction[2] : $oob();
      const _bind = count / 3 | 0;
      let _tmp = 0;
      while (true) {
        const i = _tmp;
        if (i < _bind) {
          _L: {
            let a;
            if (indexed) {
              const _tmp$2 = Math.imul(i, 3) | 0;
              a = _tmp$2 >>> 0 < indices.length ? indices[_tmp$2] : $oob();
            } else {
              a = Math.imul(i, 3) | 0;
            }
            let b;
            if (indexed) {
              const _tmp$2 = (Math.imul(i, 3) | 0) + 1 | 0;
              b = _tmp$2 >>> 0 < indices.length ? indices[_tmp$2] : $oob();
            } else {
              b = (Math.imul(i, 3) | 0) + 1 | 0;
            }
            let c;
            if (indexed) {
              const _tmp$2 = (Math.imul(i, 3) | 0) + 2 | 0;
              c = _tmp$2 >>> 0 < indices.length ? indices[_tmp$2] : $oob();
            } else {
              c = (Math.imul(i, 3) | 0) + 2 | 0;
            }
            const n = p.length / 3 | 0;
            if (a >= 0 && (b >= 0 && (c >= 0 && (a < n && (b < n && c < n))))) {
              const _tmp$2 = Math.imul(b, 3) | 0;
              const _tmp$3 = _tmp$2 >>> 0 < p.length ? p[_tmp$2] : $oob();
              const _tmp$4 = Math.imul(a, 3) | 0;
              const ux = _tmp$3 - (_tmp$4 >>> 0 < p.length ? p[_tmp$4] : $oob());
              const _tmp$5 = (Math.imul(b, 3) | 0) + 1 | 0;
              const _tmp$6 = _tmp$5 >>> 0 < p.length ? p[_tmp$5] : $oob();
              const _tmp$7 = (Math.imul(a, 3) | 0) + 1 | 0;
              const uy = _tmp$6 - (_tmp$7 >>> 0 < p.length ? p[_tmp$7] : $oob());
              const _tmp$8 = (Math.imul(b, 3) | 0) + 2 | 0;
              const _tmp$9 = _tmp$8 >>> 0 < p.length ? p[_tmp$8] : $oob();
              const _tmp$10 = (Math.imul(a, 3) | 0) + 2 | 0;
              const uz = _tmp$9 - (_tmp$10 >>> 0 < p.length ? p[_tmp$10] : $oob());
              const _tmp$11 = Math.imul(c, 3) | 0;
              const _tmp$12 = _tmp$11 >>> 0 < p.length ? p[_tmp$11] : $oob();
              const _tmp$13 = Math.imul(a, 3) | 0;
              const vx = _tmp$12 - (_tmp$13 >>> 0 < p.length ? p[_tmp$13] : $oob());
              const _tmp$14 = (Math.imul(c, 3) | 0) + 1 | 0;
              const _tmp$15 = _tmp$14 >>> 0 < p.length ? p[_tmp$14] : $oob();
              const _tmp$16 = (Math.imul(a, 3) | 0) + 1 | 0;
              const vy = _tmp$15 - (_tmp$16 >>> 0 < p.length ? p[_tmp$16] : $oob());
              const _tmp$17 = (Math.imul(c, 3) | 0) + 2 | 0;
              const _tmp$18 = _tmp$17 >>> 0 < p.length ? p[_tmp$17] : $oob();
              const _tmp$19 = (Math.imul(a, 3) | 0) + 2 | 0;
              const vz = _tmp$18 - (_tmp$19 >>> 0 < p.length ? p[_tmp$19] : $oob());
              const hx = dy * vz - dz * vy;
              const hy = dz * vx - dx * vz;
              const hz = dx * vy - dy * vx;
              const det = ux * hx + uy * hy + uz * hz;
              if (det === 0) {
                break _L;
              }
              const _tmp$20 = 0 >>> 0 < origin.length ? origin[0] : $oob();
              const _tmp$21 = Math.imul(a, 3) | 0;
              const sx = _tmp$20 - (_tmp$21 >>> 0 < p.length ? p[_tmp$21] : $oob());
              const _tmp$22 = 1 >>> 0 < origin.length ? origin[1] : $oob();
              const _tmp$23 = (Math.imul(a, 3) | 0) + 1 | 0;
              const sy = _tmp$22 - (_tmp$23 >>> 0 < p.length ? p[_tmp$23] : $oob());
              const _tmp$24 = 2 >>> 0 < origin.length ? origin[2] : $oob();
              const _tmp$25 = (Math.imul(a, 3) | 0) + 2 | 0;
              const sz = _tmp$24 - (_tmp$25 >>> 0 < p.length ? p[_tmp$25] : $oob());
              const u = (sx * hx + sy * hy + sz * hz) / det;
              if (u < 0 || u > 1) {
                break _L;
              }
              const qx = sy * uz - sz * uy;
              const qy = sz * ux - sx * uz;
              const qz = sx * uy - sy * ux;
              const v = (dx * qx + dy * qy + dz * qz) / det;
              if (v < 0 || u + v > 1) {
                break _L;
              }
              const t = (vx * qx + vy * qy + vz * qz) / det;
              if (t >= 0 && (t >= _M0FPB18double__min__value && t <= _M0FPB18double__max__value && (nearest < 0 || t < nearest))) {
                result = [t, i + 0, u, v];
                nearest = t;
              }
            } else {
              return [];
            }
            break _L;
          }
          _tmp = i + 1 | 0;
          continue;
        } else {
          break;
        }
      }
      return result;
    } else {
      return [];
    }
  } else {
    return [];
  }
}
function _M0FP36vectie8moonrend6bridge8multiply(a, b, out) {
  _M0FP26vectie8moonrend8multiply(a, b, out);
}
function _M0FP36vectie8moonrend6bridge7compose(x, y, z, w, sx, sy, sz, tx, ty, tz, out) {
  _M0FP26vectie8moonrend7compose(x, y, z, w, sx, sy, sz, tx, ty, tz, out);
}
function _M0FP36vectie8moonrend6bridge11perspective(fov, aspect, near, far) {
  return _M0FP26vectie8moonrend11perspective(fov, aspect, near, far);
}
function _M0FP36vectie8moonrend6bridge7project(m, x, y, z) {
  return _M0FP26vectie8moonrend7project(m, x, y, z);
}
function _M0FP36vectie8moonrend6bridge6invert(src, out) {
  return _M0FP26vectie8moonrend6invert(src, out);
}
function _M0FP36vectie8moonrend6bridge9intersect(p, indices, origin, direction) {
  return _M0FP26vectie8moonrend9intersect(p, indices, origin, direction);
}
function _M0FP36vectie8moonrend6bridge7normals(p, indices, out) {
  return _M0FP26vectie8moonrend7normals(p, indices, out);
}

// web/math.js
var clamp = (x, lo, hi) => Math.max(lo, Math.min(x, hi));
var MathUtils = {
  clamp,
  degToRad: (degrees) => degrees * Math.PI / 180,
  radToDeg: (r) => r * 180 / Math.PI,
  lerp: (a, b, t) => a + (b - a) * t
};
var Vector2 = class _Vector2 {
  constructor(x = 0, y = 0) {
    this.set(x, y);
  }
  set(x, y) {
    this.x = x;
    this.y = y;
    return this;
  }
  copy(v) {
    return this.set(v.x, v.y);
  }
  clone() {
    return new _Vector2(this.x, this.y);
  }
  distanceTo(v) {
    return Math.hypot(this.x - v.x, this.y - v.y);
  }
  toArray() {
    return [this.x, this.y];
  }
};
var Vector3 = class _Vector3 {
  constructor(x = 0, y = 0, z = 0) {
    this.set(x, y, z);
  }
  setY(y) {
    this.y = y;
    return this;
  }
  set(x, y, z) {
    this.x = x;
    this.y = y;
    this.z = z;
    return this;
  }
  setScalar(v) {
    return this.set(v, v, v);
  }
  fromArray(a, k = 0) {
    return this.set(a[k], a[k + 1], a[k + 2]);
  }
  fromBufferAttribute(a, i) {
    return this.fromArray(a.array, i * a.itemSize);
  }
  toArray(a = [], i = 0) {
    a[i] = this.x;
    a[i + 1] = this.y;
    a[i + 2] = this.z;
    return a;
  }
  clone() {
    return new _Vector3(this.x, this.y, this.z);
  }
  copy(v) {
    return this.set(v.x, v.y, v.z);
  }
  add(v) {
    return this.addScaledVector(v, 1);
  }
  addVectors(a, b) {
    return this.set(a.x + b.x, a.y + b.y, a.z + b.z);
  }
  sub(v) {
    return this.addScaledVector(v, -1);
  }
  subVectors(a, b) {
    return this.set(a.x - b.x, a.y - b.y, a.z - b.z);
  }
  addScaledVector(v, t) {
    return this.set(this.x + v.x * t, this.y + v.y * t, this.z + v.z * t);
  }
  multiplyScalar(t) {
    return this.set(this.x * t, this.y * t, this.z * t);
  }
  multiply(v) {
    return this.set(this.x * v.x, this.y * v.y, this.z * v.z);
  }
  divideScalar(t) {
    return this.multiplyScalar(1 / t);
  }
  lengthSq() {
    return this.dot(this);
  }
  setLength(t) {
    return this.normalize().multiplyScalar(t);
  }
  length() {
    return Math.hypot(this.x, this.y, this.z);
  }
  normalize() {
    return this.divideScalar(this.length() || 1);
  }
  negate() {
    return this.multiplyScalar(-1);
  }
  dot(v) {
    return this.x * v.x + this.y * v.y + this.z * v.z;
  }
  cross(v) {
    return this.crossVectors(this, v);
  }
  crossVectors(a, b) {
    return this.set(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x);
  }
  distanceTo(v) {
    return Math.hypot(this.x - v.x, this.y - v.y, this.z - v.z);
  }
  distanceToSquared(v) {
    return (this.x - v.x) ** 2 + (this.y - v.y) ** 2 + (this.z - v.z) ** 2;
  }
  lerp(v, t) {
    return this.set(this.x + (v.x - this.x) * t, this.y + (v.y - this.y) * t, this.z + (v.z - this.z) * t);
  }
  lerpVectors(a, b, t) {
    return this.subVectors(b, a).multiplyScalar(t).add(a);
  }
  setFromMatrixColumn(m, i) {
    return this.fromArray(m.elements, i * 4);
  }
  setFromMatrixPosition(m) {
    return this.setFromMatrixColumn(m, 3);
  }
  setFromSpherical({ radius: r, theta, phi }) {
    return this.set(
      r * Math.sin(phi) * Math.sin(theta),
      r * Math.cos(phi),
      r * Math.sin(phi) * Math.cos(theta)
    );
  }
  applyMatrix4(m) {
    const p = _M0FP36vectie8moonrend6bridge7project(m.elements, this.x, this.y, this.z);
    if (!p.length) throw RangeError("Point at infinity");
    return this.fromArray(p);
  }
  transformDirection(m) {
    const e = m.elements, { x, y, z } = this;
    return this.set(
      e[0] * x + e[4] * y + e[8] * z,
      e[1] * x + e[5] * y + e[9] * z,
      e[2] * x + e[6] * y + e[10] * z
    ).normalize();
  }
  applyQuaternion(q) {
    const a = new _Vector3(q.x, q.y, q.z), t = a.clone().cross(this).multiplyScalar(2);
    return this.addScaledVector(t, q.w).add(a.cross(t));
  }
  applyAxisAngle(axis, t) {
    return this.applyQuaternion(new Quaternion().setFromAxisAngle(axis, t));
  }
  project(camera) {
    return this.applyMatrix4(camera.matrixWorldInverse).applyMatrix4(camera.projectionMatrix);
  }
  unproject(camera) {
    return this.applyMatrix4(camera.projectionMatrixInverse).applyMatrix4(camera.matrixWorld);
  }
};
var Spherical = class {
  constructor(radius = 1, phi = 0, theta = 0) {
    Object.assign(this, { radius, phi, theta });
  }
  setFromVector3(v) {
    this.radius = v.length();
    this.phi = Math.acos(clamp(v.y / (this.radius || 1), -1, 1));
    this.theta = Math.atan2(v.x, v.z);
    return this;
  }
};
var Quaternion = class _Quaternion {
  constructor(x = 0, y = 0, z = 0, w = 1) {
    this.set(x, y, z, w);
  }
  identity() {
    return this.set(0, 0, 0, 1);
  }
  set(x, y, z, w) {
    Object.assign(this, { x, y, z, w });
    return this;
  }
  clone() {
    return new _Quaternion().copy(this);
  }
  copy(q) {
    return this.set(q.x, q.y, q.z, q.w);
  }
  normalize() {
    const { x, y, z, w } = this, r = Math.hypot(x, y, z, w);
    return r ? this.set(x / r, y / r, z / r, w / r) : this.set(0, 0, 0, 1);
  }
  invert() {
    return this.set(-this.x, -this.y, -this.z, this.w);
  }
  fromArray(a, i = 0) {
    return this.set(a[i], a[i + 1], a[i + 2], a[i + 3]);
  }
  toArray() {
    return [this.x, this.y, this.z, this.w];
  }
  setFromAxisAngle(a, t) {
    const s = Math.sin(t / 2);
    return this.set(a.x * s, a.y * s, a.z * s, Math.cos(t / 2));
  }
  setFromEuler(e) {
    this.set(0, 0, 0, 1);
    for (const letter of e.order) {
      const k = letter.toLowerCase(), s = e[k] / 2, q = new _Quaternion(0, 0, 0, Math.cos(s));
      q[k] = Math.sin(s);
      this.multiply(q);
    }
    return this;
  }
  multiply(q) {
    return this.multiplyQuaternions(this, q);
  }
  premultiply(q) {
    return this.multiplyQuaternions(q, this);
  }
  multiplyQuaternions(a, b) {
    const { x, y, z, w } = a;
    return this.set(
      w * b.x + x * b.w + y * b.z - z * b.y,
      w * b.y + y * b.w + z * b.x - x * b.z,
      w * b.z + z * b.w + x * b.y - y * b.x,
      w * b.w - x * b.x - y * b.y - z * b.z
    );
  }
  setFromUnitVectors(a, b) {
    const v = new Vector3().crossVectors(a, b);
    const w = 1 + a.dot(b);
    if (w < 1e-9) v.crossVectors(a, Math.abs(a.x) < 0.8 ? new Vector3(1, 0, 0) : new Vector3(0, 1, 0));
    return this.set(v.x, v.y, v.z, Math.max(0, w)).normalize();
  }
  setFromRotationMatrix(m) {
    const a = m.elements, d = [a[0], a[5], a[10]], trace = d[0] + d[1] + d[2];
    if (trace > 0) {
      const s2 = 2 * Math.sqrt(1 + trace);
      return this.set((a[6] - a[9]) / s2, (a[8] - a[2]) / s2, (a[1] - a[4]) / s2, s2 / 4).normalize();
    }
    const i = d.indexOf(Math.max(...d)), j = (i + 1) % 3, k = (i + 2) % 3, s = 2 * Math.sqrt(1 + d[i] - d[j] - d[k]), q = [];
    q[i] = s / 4;
    q[j] = (a[i * 4 + j] + a[j * 4 + i]) / s;
    q[k] = (a[i * 4 + k] + a[k * 4 + i]) / s;
    return this.set(...q, (a[j * 4 + k] - a[k * 4 + j]) / s).normalize();
  }
};
var Euler = class {
  constructor(x = 0, y = 0, z = 0, order = "XYZ", change = () => {
  }) {
    this.change = change;
    this.set(x, y, z, order);
  }
  set(x, y, z, order = this.order) {
    this._x = x;
    this._y = y;
    this._z = z;
    this.order = order;
    this.change(this);
    return this;
  }
  get x() {
    return this._x;
  }
  set x(v) {
    this._x = v;
    this.change(this);
  }
  get y() {
    return this._y;
  }
  set y(v) {
    this._y = v;
    this.change(this);
  }
  get z() {
    return this._z;
  }
  set z(v) {
    this._z = v;
    this.change(this);
  }
  copy(e) {
    return this.set(e.x, e.y, e.z, e.order);
  }
  setFromQuaternion(q, order = this.order) {
    const m = new Matrix4().makeRotationFromQuaternion(q).elements;
    if (order === "ZYX") {
      const y = Math.asin(clamp(-m[2], -1, 1));
      if (Math.abs(m[2]) > 0.9999999) return this.set(0, y, Math.atan2(-m[4], m[5]), order);
      return this.set(Math.atan2(m[6], m[10]), y, Math.atan2(m[1], m[0]), order);
    }
    if (order !== "XYZ") throw RangeError("Unsupported Euler order");
    return this.set(Math.atan2(-m[9], m[10]), Math.asin(clamp(m[8], -1, 1)), Math.atan2(-m[4], m[0]), order);
  }
};
var unit = new Vector3(1, 1, 1);
var zero = new Vector3();
var identity = new Quaternion();
var Matrix4 = class _Matrix4 {
  constructor() {
    this.elements = new Float64Array(16);
    this.identity();
  }
  set(...a) {
    for (let i = 0; i < 16; i++) this.elements[i] = a[i % 4 * 4 + (i >> 2)];
    return this;
  }
  identity() {
    return this.compose(zero, identity, unit);
  }
  fromArray(a, i = 0) {
    for (let k = 0; k < 16; k++) this.elements[k] = a[i + k];
    return this;
  }
  toArray(a = [], i = 0) {
    for (let k = 0; k < 16; k++) a[k + i] = this.elements[k];
    return a;
  }
  copy(m) {
    this.elements.set(m.elements);
    return this;
  }
  clone() {
    return new _Matrix4().copy(this);
  }
  multiply(m) {
    return this.multiplyMatrices(this, m);
  }
  premultiply(m) {
    return this.multiplyMatrices(m, this);
  }
  multiplyMatrices(a, b) {
    _M0FP36vectie8moonrend6bridge8multiply(a.elements, b.elements, this.elements);
    return this;
  }
  invert() {
    if (!_M0FP36vectie8moonrend6bridge6invert(this.elements, this.elements)) throw RangeError("Singular transform");
    return this;
  }
  compose(p, q, s) {
    _M0FP36vectie8moonrend6bridge7compose(q.x, q.y, q.z, q.w, s.x, s.y, s.z, p.x, p.y, p.z, this.elements);
    return this;
  }
  decompose(p, q, s) {
    const a = new Vector3().setFromMatrixColumn(this, 0), b = new Vector3().setFromMatrixColumn(this, 1), c = new Vector3().setFromMatrixColumn(this, 2);
    s.set(a.length(), b.length(), c.length());
    if (s.x * s.y * s.z === 0) throw RangeError("Singular matrix");
    if (a.clone().cross(b).dot(c) < 0) s.x = -s.x;
    p.setFromMatrixPosition(this);
    q.setFromRotationMatrix(
      new _Matrix4().makeBasis(a.divideScalar(s.x), b.divideScalar(s.y), c.divideScalar(s.z))
    );
    return this;
  }
  makeTranslation(x, y, z) {
    return this.identity().setPosition(x, y, z);
  }
  setPosition(x, y, z) {
    if (typeof x === "object") ({ x, y, z } = x);
    this.elements.set([x, y, z], 12);
    return this;
  }
  makeScale(x, y, z) {
    return this.compose(zero, identity, new Vector3(x, y, z));
  }
  makeRotationFromQuaternion(q) {
    return this.compose(zero, q, unit);
  }
  makeRotationFromEuler(e) {
    return this.makeRotationFromQuaternion(new Quaternion().setFromEuler(e));
  }
  makeRotationAxis(a, t) {
    return this.makeRotationFromQuaternion(new Quaternion().setFromAxisAngle(a, t));
  }
  makeRotationX(t) {
    return this.makeRotationAxis(new Vector3(1, 0, 0), t);
  }
  makeRotationY(t) {
    return this.makeRotationAxis(new Vector3(0, 1, 0), t);
  }
  makeRotationZ(t) {
    return this.makeRotationAxis(new Vector3(0, 0, 1), t);
  }
  makeBasis(x, y, z) {
    return this.set(x.x, y.x, z.x, 0, x.y, y.y, z.y, 0, x.z, y.z, z.z, 0, 0, 0, 0, 1);
  }
  lookAt(eye, target, up) {
    const z = eye.clone().sub(target).normalize();
    if (!z.lengthSq()) z.z = 1;
    const x = up.clone().cross(z);
    if (x.lengthSq() < 1e-15)
      x.crossVectors(Math.abs(z.x) < 0.8 ? new Vector3(1, 0, 0) : new Vector3(0, 1, 0), z);
    x.normalize();
    return this.makeBasis(x, z.clone().cross(x), z);
  }
};
MathUtils.smoothstep = (x, a, b) => {
  const t = clamp((x - a) / (b - a), 0, 1);
  return t * t * (3 - 2 * t);
};
var Plane = class {
  constructor(normal = new Vector3(1, 0, 0), constant = 0) {
    this.normal = normal;
    this.constant = constant;
  }
  setFromNormalAndCoplanarPoint(normal, v) {
    this.normal.copy(normal);
    this.constant = -normal.dot(v);
    return this;
  }
};

// web/geometry.js
var BufferAttribute = class {
  constructor(array, itemSize) {
    if (!ArrayBuffer.isView(array) || array.length % itemSize) throw RangeError("Invalid vertex buffer");
    this.array = array;
    this.itemSize = itemSize;
    this.count = array.length / itemSize;
    this.version = 0;
  }
  set needsUpdate(v) {
    if (v) this.version++;
  }
  setUsage(usage) {
    this.usage = usage;
    return this;
  }
  getX(i) {
    return this.array[i * this.itemSize];
  }
  setY(i, y) {
    this.array[i * this.itemSize + 1] = y;
    return this;
  }
  setXY(i, x, y) {
    this.array.set([x, y], i * this.itemSize);
    return this;
  }
  getY(i) {
    return this.array[i * this.itemSize + 1];
  }
  getZ(i) {
    return this.array[i * this.itemSize + 2];
  }
  setXYZ(i, x, y, z) {
    this.array.set([x, y, z], i * this.itemSize);
    return this;
  }
};
var Float32BufferAttribute = class extends BufferAttribute {
  constructor(a, n) {
    super(new Float32Array(a), n);
  }
};
var Uint32BufferAttribute = class extends BufferAttribute {
  constructor(a, n) {
    super(new Uint32Array(a), n);
  }
};
var Disposable = class {
  releases = /* @__PURE__ */ new Set();
  dispose() {
    for (const fn of this.releases) fn();
    this.releases.clear();
  }
};
var BufferGeometry = class _BufferGeometry extends Disposable {
  attributes = {};
  index = null;
  groups = [];
  addGroup(start, count, materialIndex = 0) {
    this.groups.push({ start, count, materialIndex });
    return this;
  }
  setAttribute(name, attr) {
    if (name === "position") this.boundingBox = this.boundingSphere = null;
    this.attributes[name] = attr;
    return this;
  }
  getAttribute(name) {
    return this.attributes[name];
  }
  deleteAttribute(name) {
    delete this.attributes[name];
    return this;
  }
  getIndex() {
    return this.index;
  }
  setIndex(a) {
    this.index = a === null || a instanceof BufferAttribute ? a : new Uint32BufferAttribute(a, 1);
    return this;
  }
  setFromPoints(points) {
    return this.setAttribute(
      "position",
      new Float32BufferAttribute(
        points.flatMap((v) => [v.x, v.y, v.z || 0]),
        3
      )
    );
  }
  computeVertexNormals() {
    const p = this.attributes.position.array;
    if (this.attributes.normal?.array.length !== p.length)
      this.setAttribute("normal", new BufferAttribute(new Float32Array(p.length), 3));
    const n = this.attributes.normal;
    if (!_M0FP36vectie8moonrend6bridge7normals(p, this.index?.array || [], n.array)) throw RangeError("Invalid triangle buffers");
    n.needsUpdate = true;
  }
  computeBoundingBox() {
    this.boundingBox = new Box3().expandByAttribute(this.attributes.position);
    this.boundsVersion = this.attributes.position.version;
  }
  localBounds() {
    if (!this.boundingBox || this.boundsVersion !== this.attributes.position.version)
      this.computeBoundingBox();
    return this.boundingBox;
  }
  computeBoundingSphere() {
    this.computeBoundingBox();
    const center = this.boundingBox.getCenter(new Vector3()), v = new Vector3(), p = this.attributes.position;
    let r = 0;
    for (let i = 0; i < p.count; i++) r = Math.max(r, v.fromArray(p.array, 3 * i).distanceToSquared(center));
    this.boundingSphere = new Sphere(center, Math.sqrt(r));
  }
  applyMatrix4(m) {
    const p = this.attributes.position, v = new Vector3();
    for (let i = 0; i < p.count; i++)
      v.fromArray(p.array, 3 * i).applyMatrix4(m).toArray(p.array, 3 * i);
    p.needsUpdate = true;
    this.boundingBox = this.boundingSphere = null;
    if (this.attributes.normal) this.computeVertexNormals();
    return this;
  }
  translate(x, y, z) {
    return this.applyMatrix4(new Matrix4().makeTranslation(x, y, z));
  }
  scale(x, y, z) {
    return this.applyMatrix4(new Matrix4().makeScale(x, y, z));
  }
  rotateX(a) {
    return this.applyMatrix4(new Matrix4().makeRotationX(a));
  }
  rotateY(a) {
    return this.applyMatrix4(new Matrix4().makeRotationY(a));
  }
  rotateZ(a) {
    return this.applyMatrix4(new Matrix4().makeRotationZ(a));
  }
  clone() {
    const g = new _BufferGeometry();
    for (const [k, v] of Object.entries(this.attributes))
      g.setAttribute(k, new BufferAttribute(v.array.slice(), v.itemSize));
    if (this.index) g.setIndex(new BufferAttribute(this.index.array.slice(), 1));
    g.groups = this.groups.map((group) => ({ ...group }));
    return g;
  }
};
var Sphere = class {
  constructor(center = new Vector3(), radius = 0) {
    this.center = center;
    this.radius = radius;
  }
};
var Box3 = class _Box3 {
  clone() {
    return new _Box3(this.min.clone(), this.max.clone());
  }
  constructor(min = new Vector3().setScalar(Infinity), max = new Vector3().setScalar(-Infinity)) {
    this.min = min;
    this.max = max;
  }
  makeEmpty() {
    this.min.setScalar(Infinity);
    this.max.setScalar(-Infinity);
    return this;
  }
  isEmpty() {
    return this.max.x < this.min.x || this.max.y < this.min.y || this.max.z < this.min.z;
  }
  expandByPoint(v) {
    this.min.set(Math.min(this.min.x, v.x), Math.min(this.min.y, v.y), Math.min(this.min.z, v.z));
    this.max.set(Math.max(this.max.x, v.x), Math.max(this.max.y, v.y), Math.max(this.max.z, v.z));
    return this;
  }
  expandByAttribute(a, m) {
    const v = new Vector3();
    for (let i = 0; i < a.count; i++) {
      v.fromArray(a.array, i * a.itemSize);
      if (m) v.applyMatrix4(m);
      this.expandByPoint(v);
    }
    return this;
  }
  expandTransformed(box, m) {
    if (box.isEmpty()) return this;
    const p = new Vector3();
    for (let i = 0; i < 8; i++) {
      p.set((i & 1 ? box.max : box.min).x, (i & 2 ? box.max : box.min).y, (i & 4 ? box.max : box.min).z);
      this.expandByPoint(p.applyMatrix4(m));
    }
    return this;
  }
  intersectsRay(origin, direction) {
    let near = 0, far = Infinity;
    for (const k of ["x", "y", "z"]) {
      if (direction[k] === 0) {
        if (origin[k] < this.min[k] || origin[k] > this.max[k]) return false;
        continue;
      }
      const a = (this.min[k] - origin[k]) / direction[k], b = (this.max[k] - origin[k]) / direction[k];
      near = Math.max(near, Math.min(a, b));
      far = Math.min(far, Math.max(a, b));
      if (near > far) return false;
    }
    return !this.isEmpty();
  }
  expandByObject(o) {
    o.updateWorldMatrix(true, true);
    o.traverse((n) => {
      if (!n.geometry?.attributes.position) return;
      const box = n.geometry.localBounds();
      if (n.isInstancedMesh) {
        const transform = new Matrix4();
        for (let i = 0; i < n.count; i++) {
          n.getMatrixAt(i, transform);
          this.expandTransformed(box, transform.premultiply(n.matrixWorld));
        }
      } else this.expandTransformed(box, n.matrixWorld);
    });
    return this;
  }
  union(box) {
    if (!box.isEmpty()) this.expandByPoint(box.min).expandByPoint(box.max);
    return this;
  }
  expandByScalar(delta) {
    const v = new Vector3().setScalar(delta);
    this.min.sub(v);
    this.max.add(v);
    return this;
  }
  setFromObject(o) {
    return this.makeEmpty().expandByObject(o);
  }
  getCenter(v) {
    return this.isEmpty() ? v.setScalar(0) : v.addVectors(this.min, this.max).multiplyScalar(0.5);
  }
  getSize(v) {
    return this.isEmpty() ? v.setScalar(0) : v.subVectors(this.max, this.min);
  }
  getBoundingSphere(s) {
    this.getCenter(s.center);
    s.radius = this.getSize(new Vector3()).length() / 2;
    return s;
  }
};
function populate(g, p, uv, idx) {
  g.setAttribute("position", new Float32BufferAttribute(p, 3));
  if (uv) g.setAttribute("uv", new Float32BufferAttribute(uv, 2));
  if (idx) g.setIndex(idx);
  g.computeVertexNormals();
}
var PlaneGeometry = class extends BufferGeometry {
  constructor(width = 1, height = 1) {
    super();
    const x = width / 2, y = height / 2;
    populate(this, [-x, -y, 0, x, -y, 0, x, y, 0, -x, y, 0], [0, 0, 1, 0, 1, 1, 0, 1], [0, 1, 2, 0, 2, 3]);
  }
};
var BoxGeometry = class extends BufferGeometry {
  constructor(w = 1, h = 1, d = 1) {
    super();
    const sizes = [w / 2, h / 2, d / 2], p = [], uv = [], idx = [];
    for (let i = 0; i < 3; i++)
      for (const side of [-1, 1]) {
        const k = p.length / 3;
        for (const [a, b] of [
          [-1, -1],
          [1, -1],
          [1, 1],
          [-1, 1]
        ]) {
          const v = sizes.slice();
          v[i] *= side;
          v[(i + 1) % 3] *= a * side;
          v[(i + 2) % 3] *= b;
          p.push(...v);
          uv.push((a + 1) / 2, (b + 1) / 2);
        }
        idx.push(k, k + 1, k + 2, k, k + 2, k + 3);
      }
    populate(this, p, uv, idx);
  }
};
var SphereGeometry = class extends BufferGeometry {
  constructor(radius = 1, cols = 32, rows = 16) {
    super();
    const p = [], uv = [], idx = [];
    for (let j = 0; j <= rows; j++)
      for (let i = 0; i <= cols; i++) {
        const u = i / cols, v = j / rows, a = 2 * Math.PI * u, b = Math.PI * v;
        p.push(-Math.cos(a) * Math.sin(b) * radius, Math.cos(b) * radius, Math.sin(a) * Math.sin(b) * radius);
        uv.push(u, 1 - v);
        if (i < cols && j < rows) {
          const k = j * (cols + 1) + i, l = k + cols + 1;
          if (j > 0) idx.push(k, l, k + 1);
          if (j + 1 < rows) idx.push(k + 1, l, l + 1);
        }
      }
    populate(this, p, uv, idx);
    this.setAttribute(
      "normal",
      new Float32BufferAttribute(
        p.map((x) => x / radius),
        3
      )
    );
  }
};
var ConvexGeometry = class extends BufferGeometry {
  constructor(points) {
    super();
    if (points.length < 4) throw RangeError("Hull needs four vertices");
    const delta = (i, j) => points[i].clone().sub(points[j]);
    const farthest = (fn) => {
      let max = 0, best = -1;
      for (let i = 0; i < points.length; i++) {
        const value = fn(i);
        if (value > max) {
          best = i;
          max = value;
        }
      }
      if (best < 0) throw RangeError("Degenerate hull");
      return best;
    };
    const a = 0, b = farthest((i) => points[i].distanceToSquared(points[a])), ab = delta(b, a);
    const c = farthest((i) => delta(i, a).cross(ab).lengthSq()), normal = ab.clone().cross(delta(c, a)).normalize();
    const d = farthest((i) => Math.abs(delta(i, a).dot(normal)));
    const inside = points[a].clone().add(points[b]).add(points[c]).add(points[d]).multiplyScalar(0.25);
    const eps = ab.length() * 1e-9;
    function face(i, j, k) {
      const n = delta(j, i).cross(delta(k, i)).normalize();
      if (n.dot(inside.clone().sub(points[i])) > 0) {
        n.negate();
        [j, k] = [k, j];
      }
      return { i, j, k, n, offset: n.dot(points[i]) };
    }
    let faces = [face(a, b, c), face(a, b, d), face(b, c, d), face(c, a, d)];
    const N = points.length;
    for (let t = 0; t < N; t++) {
      let edge = function(i, j) {
        if (!edges.delete(j * N + i)) edges.set(i * N + j, [i, j]);
      };
      const edges = /* @__PURE__ */ new Map();
      const kept = [];
      for (const f of faces) {
        if (f.n.dot(points[t]) - f.offset <= eps) {
          kept.push(f);
          continue;
        }
        edge(f.i, f.j);
        edge(f.j, f.k);
        edge(f.k, f.i);
      }
      for (const [i, j] of edges.values()) kept.push(face(i, j, t));
      faces = kept;
    }
    populate(
      this,
      points.flatMap((v) => v.toArray()),
      null,
      faces.flatMap((f) => [f.i, f.j, f.k])
    );
  }
};
function revolve(g, rings, n) {
  const p = [], uv = [], indices = [];
  for (let j = 0; j < rings.length; j++) {
    const [r, y] = rings[j];
    for (let i = 0; i <= n; i++) {
      const a = i * 2 * Math.PI / n;
      p.push(Math.sin(a) * r, y, Math.cos(a) * r);
      uv.push(i / n, j / (rings.length - 1));
      if (i === n || !j) continue;
      const b = j * (n + 1) + i, k = b - n - 1;
      if (rings[j - 1][0] > 0) indices.push(k, k + 1, b);
      if (r > 0) indices.push(b, k + 1, b + 1);
    }
  }
  populate(g, p, uv, indices);
}
var CylinderGeometry = class extends BufferGeometry {
  constructor(top = 1, bottom = 1, height = 1, n = 16, rows = 1, open = false) {
    super();
    const b = -height / 2, t = height / 2;
    const rings = Array.from({ length: rows + 1 }, (_, i) => [
      bottom + (top - bottom) * i / rows,
      b + i * height / rows
    ]);
    if (!open) {
      rings.unshift([0, b], [bottom, b]);
      rings.push([top, t], [0, t]);
    }
    revolve(this, rings, n);
  }
};
var CapsuleGeometry = class extends BufferGeometry {
  constructor(radius = 1, length = 1, steps = 6, n = 16) {
    super();
    const rings = [];
    for (const sign of [-1, 1])
      for (let j = 0; j <= steps; j++) {
        const a = Math.PI * 0.5 * (j / steps + (sign < 0 ? -1 : 0));
        rings.push([radius * Math.cos(a), sign * length / 2 + radius * Math.sin(a)]);
      }
    revolve(this, rings, n);
  }
};
var ConeGeometry = class extends CylinderGeometry {
  constructor(r = 1, h = 1, n = 12, rows = 1, open = false) {
    super(0, r, h, n, rows, open);
  }
};
var RingGeometry = class extends BufferGeometry {
  constructor(inner = 0.5, outer = 1, n = 32, rows = 1, start = 0, arc = 2 * Math.PI) {
    super();
    const p = [], uv = [], idx = [];
    for (let j = 0; j <= rows; j++)
      for (let i = 0; i <= n; i++) {
        const a = start + arc * i / n, r = inner + (outer - inner) * j / rows, x = r * Math.cos(a), y = r * Math.sin(a);
        p.push(x, y, 0);
        uv.push(0.5 + x / (2 * outer), 0.5 + y / (2 * outer));
        if (i < n && j < rows) {
          const k = j * (n + 1) + i, b = k + n + 1;
          idx.push(k, b, b + 1, k, b + 1, k + 1);
        }
      }
    populate(this, p, uv, idx);
  }
};
var CircleGeometry = class extends RingGeometry {
  constructor(radius = 1, n = 32, start = 0, arc = 2 * Math.PI) {
    super(0, radius, n, 1, start, arc);
  }
};
var IcosahedronGeometry = class extends BufferGeometry {
  constructor(radius = 1, detail = 0) {
    super();
    if (detail > 6) throw RangeError("Subdivision limit exceeded");
    const t = (1 + Math.sqrt(5)) / 2, points = [];
    for (const a of [-1, 1])
      for (const b of [-t, t]) points.push(new Vector3(0, a, b), new Vector3(a, b, 0), new Vector3(b, 0, a));
    const seed = new ConvexGeometry(points), p = [];
    function triangle(a, b, c, steps) {
      if (steps <= 0) {
        for (const v of [a, b, c]) p.push(...v.clone().setLength(radius).toArray());
        return;
      }
      const ab = a.clone().lerp(b, 0.5), bc = b.clone().lerp(c, 0.5), ca = c.clone().lerp(a, 0.5);
      triangle(a, ab, ca, steps - 1);
      triangle(ab, b, bc, steps - 1);
      triangle(ca, bc, c, steps - 1);
      triangle(ab, bc, ca, steps - 1);
    }
    for (let k = 0; k < seed.index.count; k += 3) {
      const i = seed.index.array;
      triangle(points[i[k]], points[i[k + 1]], points[i[k + 2]], detail);
    }
    populate(this, p);
    if (detail > 0) {
      const n = this.attributes.normal;
      for (let i = 0; i < p.length; i++) n.array[i] = p[i] / radius;
    }
  }
};

// web/scene.js
var FrontSide = 0;
var BackSide = 1;
var DoubleSide = 2;
var RepeatWrapping = 1;
var SRGBColorSpace = "srgb";
var PCFSoftShadowMap = "pcf";
var linear = (x) => x <= 0.04045 ? x / 12.92 : ((x + 0.055) / 1.055) ** 2.4;
var Color = class _Color {
  isColor = true;
  getHex() {
    const encode = (v) => Math.round(Math.min(1, Math.max(0, v <= 31308e-7 ? v * 12.92 : 1.055 * v ** (1 / 2.4) - 0.055)) * 255);
    return encode(this.r) * 65536 + encode(this.g) * 256 + encode(this.b);
  }
  constructor(r = 16777215, g, b) {
    if (g === void 0) this.set(r);
    else this.setRGB(r, g, b);
  }
  set(v) {
    if (v instanceof _Color) return this.copy(v);
    if (typeof v === "number") return this.setHex(v);
    if (/^#[0-9a-f]{3}$/i.test(v))
      v = "#" + v.slice(1).split("").map((s) => s + s).join("");
    if (/^#[0-9a-f]{6}$/i.test(v)) return this.setHex(parseInt(v.slice(1), 16));
    throw TypeError("Unsupported color " + v);
  }
  setHex(c) {
    return this.setRGB(
      linear((c >>> 16 & 255) / 255),
      linear((c >>> 8 & 255) / 255),
      linear((c & 255) / 255)
    );
  }
  setRGB(r, g, b) {
    Object.assign(this, { r, g, b });
    return this;
  }
  setHSL(h, s, l) {
    const light = clamp(l, 0, 1), chroma = clamp(s, 0, 1) * Math.min(light, 1 - light);
    const channel = (k) => {
      const x = ((h * 12 + k) % 12 + 12) % 12;
      return light - chroma * Math.max(-1, Math.min(x - 3, 9 - x, 1));
    };
    return this.setRGB(channel(0), channel(8), channel(4));
  }
  offsetHSL(h, s, l) {
    const { r, g, b } = this, hi = Math.max(r, g, b), lo = Math.min(r, g, b), d = hi - lo, L = (hi + lo) / 2;
    const H = d === 0 ? 0 : (hi === r ? (g - b) / d : hi === g ? 2 + (b - r) / d : 4 + (r - g) / d) / 6;
    return this.setHSL(H + h, (d === 0 ? 0 : d / (1 - Math.abs(2 * L - 1))) + s, L + l);
  }
  copy(v) {
    return this.setRGB(v.r, v.g, v.b);
  }
  clone() {
    return new _Color(this);
  }
  multiplyScalar(v) {
    return this.setRGB(this.r * v, this.g * v, this.b * v);
  }
  toArray() {
    return [this.r, this.g, this.b];
  }
  lerp(v, t) {
    return this.setRGB(this.r + (v.r - this.r) * t, this.g + (v.g - this.g) * t, this.b + (v.b - this.b) * t);
  }
};
var CanvasTexture = class extends Disposable {
  constructor(image) {
    super();
    this.image = image;
    this.isTexture = true;
    this.version = 1;
    this.repeat = new Vector2(1, 1);
    this.offset = new Vector2();
    this.flipY = true;
  }
  set needsUpdate(v) {
    if (v) this.version++;
  }
};
var TextureLoader = class {
  load(url, loaded, progress, failed) {
    const image = new Image(), tex = new CanvasTexture(image);
    image.onload = () => {
      tex.needsUpdate = true;
      loaded?.(tex);
    };
    image.onerror = failed || null;
    image.src = url;
    return tex;
  }
};
var Material = class extends Disposable {
  userData = {};
  constructor({ color = 16777215, ...options } = {}) {
    super();
    this.color = new Color(color);
    this.visible = true;
    this.opacity = 1;
    this.depthWrite = true;
    this.depthTest = true;
    this.colorWrite = true;
    this.side = FrontSide;
    this.transparent = false;
    Object.assign(this, options);
  }
  clone() {
    const { releases, ...values } = this;
    return new this.constructor(values);
  }
};
var MeshBasicMaterial = class extends Material {
};
var MeshStandardMaterial = class extends Material {
  lit = true;
  constructor({ emissive = 0, emissiveIntensity = 1, ...props } = {}) {
    super(props);
    this.emissive = new Color(emissive);
    this.emissiveIntensity = emissiveIntensity;
  }
};
var LineBasicMaterial = class extends Material {
};
var ShadowMaterial = class extends Material {
  isShadow = true;
  transparent = true;
};
var ShaderMaterial = class extends Material {
  custom = true;
};
var Fog = class {
  constructor(color, near, far) {
    this.color = new Color(color);
    this.near = near;
    this.far = far;
  }
};
var FogExp2 = class {
  constructor(color, density) {
    this.color = new Color(color);
    this.density = density;
  }
};
var seq = 0;
var Object3D = class {
  constructor() {
    this.id = ++seq;
    this.children = [];
    this.parent = null;
    this.userData = {};
    this.name = "";
    this.visible = true;
    this.renderOrder = 0;
    this.matrixAutoUpdate = true;
    this.position = new Vector3();
    this.up = new Vector3(0, 1, 0);
    this.scale = new Vector3(1, 1, 1);
    this.quaternion = new Quaternion();
    this.rotation = new Euler(0, 0, 0, "XYZ", (e) => this.quaternion.setFromEuler(e));
    this.matrix = new Matrix4();
    this.matrixWorld = new Matrix4();
  }
  add(...nodes) {
    for (const n of nodes) {
      for (let p = this; p; p = p.parent) if (n === p) throw Error("Cyclic scene");
      n.removeFromParent();
      n.parent = this;
      this.children.push(n);
    }
    return this;
  }
  remove(...nodes) {
    for (const n of nodes) {
      const i = this.children.indexOf(n);
      if (i >= 0) {
        this.children.splice(i, 1);
        n.parent = null;
      }
    }
    return this;
  }
  removeFromParent() {
    this.parent?.remove(this);
    return this;
  }
  clear() {
    return this.remove(...this.children);
  }
  traverse(fn) {
    fn(this);
    for (const c of this.children) c.traverse(fn);
  }
  getObjectByName(name) {
    if (this.name === name) return this;
    for (const n of this.children) {
      const hit = n.getObjectByName(name);
      if (hit) return hit;
    }
  }
  traverseVisible(fn) {
    if (this.visible) {
      fn(this);
      for (const c of this.children) c.traverseVisible(fn);
    }
  }
  updateMatrix() {
    this.matrix.compose(this.position, this.quaternion, this.scale);
  }
  applyMatrix4(m) {
    if (this.matrixAutoUpdate) this.updateMatrix();
    this.matrix.premultiply(m).decompose(this.position, this.quaternion, this.scale);
    return this;
  }
  clone(recursive = true) {
    const o = this.isInstancedMesh ? new InstancedMesh(this.geometry, this.material, this.count) : this.isSprite ? new Sprite(this.material) : new this.constructor(this.geometry, this.material);
    for (const k of [
      "name",
      "visible",
      "castShadow",
      "receiveShadow",
      "renderOrder",
      "matrixAutoUpdate",
      "frustumCulled"
    ])
      o[k] = this[k];
    o.position.copy(this.position);
    o.scale.copy(this.scale);
    o.rotation.copy(this.rotation);
    o.quaternion.copy(this.quaternion);
    o.matrix.copy(this.matrix);
    o.up.copy(this.up);
    o.userData = { ...this.userData };
    if (this.isInstancedMesh) {
      o.instanceMatrix.array.set(this.instanceMatrix.array.subarray(0, this.count * 16));
      if (this.instanceColor) o.instanceColor = new Float32BufferAttribute(this.instanceColor.array, 3);
    }
    if (recursive) for (const c of this.children) o.add(c.clone());
    return o;
  }
  updateWorldMatrix(parents, children) {
    if (parents) this.parent?.updateWorldMatrix(true, false);
    if (this.matrixAutoUpdate) this.updateMatrix();
    if (this.parent) this.matrixWorld.multiplyMatrices(this.parent.matrixWorld, this.matrix);
    else this.matrixWorld.copy(this.matrix);
    if (children) for (const n of this.children) n.updateWorldMatrix(false, true);
  }
  updateMatrixWorld() {
    this.updateWorldMatrix(false, true);
  }
  getWorldPosition(out) {
    this.updateWorldMatrix(true, false);
    return out.setFromMatrixPosition(this.matrixWorld);
  }
  localToWorld(v) {
    this.updateWorldMatrix(true, false);
    return v.applyMatrix4(this.matrixWorld);
  }
  worldToLocal(v) {
    this.updateWorldMatrix(true, false);
    return v.applyMatrix4(this.matrixWorld.clone().invert());
  }
  lookAt(v, y, z) {
    const p = typeof v === "object" ? v : new Vector3(v, y, z);
    this.quaternion.setFromRotationMatrix(
      this.isCamera ? new Matrix4().lookAt(this.position, p, this.up) : new Matrix4().lookAt(p, this.position, this.up)
    );
  }
  getWorldDirection(out) {
    this.updateWorldMatrix(true, false);
    return out.setFromMatrixColumn(this.matrixWorld, 2).normalize().multiplyScalar(this.isCamera ? -1 : 1);
  }
  rotateOnAxis(axis, t) {
    this.quaternion.multiply(new Quaternion().setFromAxisAngle(axis, t));
    return this;
  }
  rotateX(t) {
    return this.rotateOnAxis(new Vector3(1, 0, 0), t);
  }
  rotateY(t) {
    return this.rotateOnAxis(new Vector3(0, 1, 0), t);
  }
  rotateZ(t) {
    return this.rotateOnAxis(new Vector3(0, 0, 1), t);
  }
};
var Scene = class extends Object3D {
};
var Group = class extends Object3D {
  isGroup = true;
};
var Mesh = class extends Object3D {
  constructor(geometry, material) {
    super();
    this.geometry = geometry;
    this.material = material;
    this.isMesh = true;
  }
};
var LineSegments = class extends Mesh {
  mode = "LINES";
  isMesh = false;
};
var Line = class extends LineSegments {
  mode = "LINE_STRIP";
};
var LineLoop = class extends LineSegments {
  mode = "LINE_LOOP";
};
var GridHelper = class extends LineSegments {
  constructor(size = 10, n = 10, center = 6710886, other = 11184810) {
    const g = new BufferGeometry(), p = [], rgb = [], r = size / 2;
    for (let i = 0; i <= n; i++) {
      const k = size * i / n - r, c = new Color(i * 2 === n ? center : other).toArray();
      const steps = Math.max(1, Math.min(256, Math.ceil(size / 3)));
      for (let j = 0; j < steps; j++) {
        const a = size * j / steps - r, b = size * (j + 1) / steps - r;
        p.push(a, 0, k, b, 0, k, k, 0, a, k, 0, b);
        for (let v = 0; v < 4; v++) rgb.push(...c);
      }
    }
    g.setAttribute("position", new Float32BufferAttribute(p, 3)).setAttribute(
      "color",
      new Float32BufferAttribute(rgb, 3)
    );
    super(g, new LineBasicMaterial({ vertexColors: true }));
  }
};
var PerspectiveCamera = class extends Object3D {
  isPerspectiveCamera = true;
  setViewOffset(width, height, x, y, w, h) {
    this.aspect = width / height;
    this.view = { width, height, x, y, w, h };
    this.updateProjectionMatrix();
  }
  clearViewOffset() {
    this.view = null;
    this.updateProjectionMatrix();
  }
  constructor(fov = 50, aspect = 1, near = 0.1, far = 2e3) {
    super();
    Object.assign(this, { fov, aspect, near, far, zoom: 1, isCamera: true });
    this.projectionMatrix = new Matrix4();
    this.matrixWorldInverse = new Matrix4();
    this.projectionMatrixInverse = new Matrix4();
    this.updateProjectionMatrix();
  }
  updateProjectionMatrix() {
    const p = _M0FP36vectie8moonrend6bridge11perspective(this.fov * Math.PI / 180, this.aspect, this.near, this.far);
    if (!p.length || !(this.zoom > 0)) throw Error("Invalid frustum");
    p[0] *= this.zoom;
    p[5] *= this.zoom;
    if (this.view) {
      const { width, height, x, y, w, h } = this.view;
      p[0] *= width / w;
      p[5] *= height / h;
      p[8] = (2 * x + w - width) / w;
      p[9] = (height - 2 * y - h) / h;
    }
    this.projectionMatrix.fromArray(p);
    this.projectionMatrixInverse.copy(this.projectionMatrix).invert();
  }
  updateWorldMatrix(a, b) {
    super.updateWorldMatrix(a, b);
    this.matrixWorldInverse.copy(this.matrixWorld).invert();
  }
};
var HemisphereLight = class extends Object3D {
  constructor(color, ground, intensity = 1) {
    super();
    this.color = this.sky = new Color(color);
    this.groundColor = this.ground = new Color(ground);
    this.intensity = intensity;
    this.position.y = 1;
  }
};
var DirectionalLight = class extends Object3D {
  constructor(color, intensity = 1) {
    super();
    this.position.y = 1;
    this.directional = true;
    this.color = new Color(color);
    this.intensity = intensity;
    this.target = new Object3D();
    this.shadow = Object.assign(new Disposable(), {
      mapSize: new Vector2(1024, 1024),
      camera: new OrthographicCamera(-5, 5, 5, -5, 0.1, 50),
      bias: 0,
      normalBias: 0
    });
  }
};
var Raycaster = class {
  constructor(origin = new Vector3(), direction = new Vector3(0, 0, -1), near = 0, far = Infinity) {
    this.ray = {
      origin,
      direction,
      intersectPlane(plane, out) {
        const den = direction.dot(plane.normal), num = -origin.dot(plane.normal) - plane.constant;
        if (!den) return num === 0 ? out.copy(origin) : null;
        return num / den < 0 ? null : out.copy(origin).addScaledVector(direction, num / den);
      }
    };
    this.near = near;
    this.far = far;
  }
  setFromCamera(v, camera) {
    camera.updateWorldMatrix(true, false);
    if (camera.isOrthographicCamera) {
      this.ray.origin.set(v.x, v.y, (camera.near + camera.far) / (camera.near - camera.far)).unproject(camera);
      camera.getWorldDirection(this.ray.direction);
      return;
    }
    this.ray.origin.setFromMatrixPosition(camera.matrixWorld);
    this.ray.direction.set(v.x, v.y, 0).unproject(camera).sub(this.ray.origin).normalize();
  }
  intersectObject(node, recursive = true) {
    return this.intersectObjects([node], recursive);
  }
  intersectObjects(nodes, recursive = true) {
    const hits = [];
    const visit = (node) => {
      if (!node.visible) return;
      if (node.isMesh && node.geometry.attributes.position) {
        const m = new Matrix4();
        for (let i = 0; i < (node.isInstancedMesh ? node.count : 1); i++) {
          if (node.isInstancedMesh) node.getMatrixAt(i, m).premultiply(node.matrixWorld);
          else m.copy(node.matrixWorld);
          const inv = m.clone().invert(), o = this.ray.origin.clone().applyMatrix4(inv), d = this.ray.direction.clone().transformDirection(inv);
          const g = node.geometry;
          if (!g.localBounds().intersectsRay(o, d)) continue;
          const hit = _M0FP36vectie8moonrend6bridge9intersect(g.attributes.position.array, g.index?.array || [], o.toArray(), d.toArray());
          if (hit.length) {
            const point = o.addScaledVector(d, hit[0]).applyMatrix4(m), distance = point.distanceTo(this.ray.origin);
            if (distance >= this.near && distance <= this.far)
              hits.push({
                point,
                distance,
                object: node,
                faceIndex: hit[1],
                instanceId: node.isInstancedMesh ? i : void 0
              });
          }
        }
      }
      if (recursive) node.children.forEach(visit);
    };
    for (const node of nodes) {
      node.updateWorldMatrix(true, recursive);
      visit(node);
    }
    return hits.sort((a, b) => a.distance - b.distance);
  }
};
var AxesHelper = class extends LineSegments {
  constructor(s = 1) {
    const g = new BufferGeometry();
    g.setAttribute(
      "position",
      new Float32BufferAttribute([0, 0, 0, s, 0, 0, 0, 0, 0, 0, s, 0, 0, 0, 0, 0, 0, s], 3)
    );
    g.setAttribute(
      "color",
      new Float32BufferAttribute([1, 0, 0, 1, 0.3, 0, 0, 1, 0, 0.3, 1, 0, 0, 0, 1, 0, 0.3, 1], 3)
    );
    super(g, new LineBasicMaterial({ vertexColors: true }));
  }
};
var ACESFilmicToneMapping = 1;
var NeutralToneMapping = 2;
var DynamicDrawUsage = 35048;
var AdditiveBlending = 2;
var InstancedMesh = class extends Mesh {
  constructor(g, m, count) {
    super(g, m);
    if (!Number.isSafeInteger(count) || count < 0 || count > 1e6)
      throw RangeError("Invalid instance count");
    this.isInstancedMesh = true;
    this.count = count;
    this.releases = /* @__PURE__ */ new Set();
    this.instanceMatrix = new Float32BufferAttribute(new Float32Array(count * 16), 16);
    this.instanceColor = null;
    const id = new Matrix4();
    for (let i = 0; i < count; i++) this.setMatrixAt(i, id);
  }
  setMatrixAt(i, m) {
    this.instanceMatrix.array.set(m.elements, i * 16);
  }
  getMatrixAt(i, m) {
    return m.fromArray(this.instanceMatrix.array, i * 16);
  }
  computeBoundingBox() {
    if (!this.geometry.boundingBox) this.geometry.computeBoundingBox();
    const { min, max } = this.geometry.boundingBox, box = new Box3(), m = new Matrix4(), v = new Vector3();
    for (let i = 0; i < this.count; i++) {
      this.getMatrixAt(i, m);
      for (let j = 0; j < 8; j++)
        box.expandByPoint(
          v.set(j & 1 ? max.x : min.x, j & 2 ? max.y : min.y, j & 4 ? max.z : min.z).applyMatrix4(m)
        );
    }
    this.boundingBox = box;
  }
  computeBoundingSphere() {
    this.computeBoundingBox();
    this.boundingSphere = this.boundingBox.getBoundingSphere(new Sphere());
  }
  setColorAt(i, c) {
    if (!this.instanceColor)
      this.instanceColor = new Float32BufferAttribute(
        new Float32Array(this.instanceMatrix.count * 3).fill(1),
        3
      );
    this.instanceColor.setXYZ(i, c.r, c.g, c.b);
  }
  dispose() {
    for (const fn of this.releases) fn();
    this.releases.clear();
  }
};
var Box3Helper = class extends LineSegments {
  constructor(box, color = 16763904) {
    const g = new BufferGeometry().setAttribute(
      "position",
      new Float32BufferAttribute(new Float32Array(24), 3)
    );
    const edges = [];
    for (let i = 0; i < 8; i++) for (const k of [1, 2, 4]) if (!(i & k)) edges.push(i, i + k);
    g.setIndex(edges);
    super(g, new LineBasicMaterial({ color }));
    this.box = box;
  }
  updateMatrix() {
    const { min, max } = this.box, a = this.geometry.attributes.position;
    for (let i = 0; i < 8; i++)
      a.setXYZ(i, i & 1 ? max.x : min.x, i & 2 ? max.y : min.y, i & 4 ? max.z : min.z);
    a.needsUpdate = true;
    super.updateMatrix();
  }
};
var OrthographicCamera = class extends Object3D {
  constructor(left = -1, right = 1, top = 1, bottom = -1, near = 0.1, far = 2e3) {
    super();
    Object.assign(this, {
      left,
      right,
      top,
      bottom,
      near,
      far,
      zoom: 1,
      isCamera: true,
      isOrthographicCamera: true
    });
    this.matrixWorldInverse = new Matrix4();
    this.projectionMatrix = new Matrix4();
    this.projectionMatrixInverse = new Matrix4();
    this.updateProjectionMatrix();
  }
  updateProjectionMatrix() {
    const { left: l, right: r, top: t, bottom: b, near: n, far: f, zoom: z } = this;
    this.projectionMatrix.set(
      2 * z / (r - l),
      0,
      0,
      -(r + l) * z / (r - l),
      0,
      2 * z / (t - b),
      0,
      -(t + b) * z / (t - b),
      0,
      0,
      -2 / (f - n),
      -(f + n) / (f - n),
      0,
      0,
      0,
      1
    );
    this.projectionMatrixInverse.copy(this.projectionMatrix).invert();
  }
  updateWorldMatrix(a, b) {
    super.updateWorldMatrix(a, b);
    this.matrixWorldInverse.copy(this.matrixWorld).invert();
  }
};
var AmbientLight = class extends Object3D {
  constructor(color = 16777215, intensity = 1) {
    super();
    this.color = new Color(color);
    this.intensity = intensity;
    this.ambient = true;
  }
};
var PointLight = class extends Object3D {
  constructor(color = 16777215, intensity = 1, distance = 0, decay = 2) {
    super();
    this.color = new Color(color);
    Object.assign(this, { intensity, distance, decay, point: true });
  }
};
var SpriteMaterial = class extends MeshBasicMaterial {
  transparent = true;
};
var SpotLight = class extends PointLight {
  constructor(color, intensity = 1, distance = 0, angle = Math.PI / 3, penumbra = 0, decay = 2) {
    super(color, intensity, distance, decay);
    Object.assign(this, { isSpotLight: true, angle, penumbra, target: new Object3D() });
  }
};
var Sprite = class extends Mesh {
  constructor(material = new SpriteMaterial()) {
    super(new PlaneGeometry(), material);
    this.isSprite = true;
    this.center = new Vector2(0.5, 0.5);
  }
};
var Reflector = class extends Mesh {
  constructor(geometry, { color = 16777215, textureWidth = 512, textureHeight = 512, clipBias = 0 } = {}) {
    super(geometry, new MeshBasicMaterial({ color }));
    Object.assign(this, { textureWidth, textureHeight, clipBias, water: true, target: new Disposable() });
  }
  getRenderTarget() {
    return this.target;
  }
  onBeforeRender(renderer, scene, camera) {
    renderer.reflect(scene, camera, this);
  }
};

// web/shaders.js
var vertexHead = `#version 300 es
precision highp float;
layout(location=0) in vec3 position;
layout(location=1) in vec3 normal;
layout(location=2) in vec3 color;
layout(location=3) in vec2 uv;
layout(location=4) in mat4 batch;
layout(location=8) in vec3 instanceTint;
uniform bool instanced,instanceColor;
uniform mat4 modelMatrix,modelViewMatrix,viewMatrix,projectionMatrix;
uniform vec3 cameraPosition;
`;
var fragmentHead = `#version 300 es
precision highp float;
out vec4 frag;
uniform vec3 cameraPosition;
`;
var depthVertex = vertexHead + `
uniform mat4 lightMatrix;
void main(){gl_Position=lightMatrix*modelMatrix*(instanced?batch*vec4(position,1.):vec4(position,1.));}`;
var depthFragment = fragmentHead + "void main(){frag=vec4(1.);}";
var vertex = vertexHead + `
out vec3 world,worldNormal,tint;
uniform bool useColor;
out vec2 uv0;
void main(){
 mat4 model=instanced?modelMatrix*batch:modelMatrix;
 vec4 p=model*vec4(position,1.);
 world=p.xyz;
 worldNormal=transpose(inverse(mat3(model)))*normal;
 tint=(useColor?color:vec3(1.))*(instanceColor?instanceTint:vec3(1.));
 uv0=uv;
 gl_Position=projectionMatrix*viewMatrix*p;
}`;
var fragment = fragmentHead + `
in vec3 world,worldNormal,tint;
in vec2 uv0;
uniform vec3 base,sky,ground,up,lightColor[4],lightDir[4],fogColor,emission;
uniform float alpha,roughness,metalness,bumpHeight,fogStart,fogEnd,fogDensity,shadowBias;
uniform int lightCount,localCount,tone;
uniform vec3 ambient,localPosition[12],localColor[12];
uniform vec2 falloff[12];
uniform vec3 coneDirection[12];
uniform vec2 cone[12];
uniform float roomStrength;
uniform float exposure;
uniform bool lit,useColor,useMap,useBump,receive,shadowOnly,useEmissionMap,emissionSRGB;
uniform vec2 tile,bumpTile,offsetUV,bumpOffset,emissionTile,emissionOffset;
uniform mat4 lightMatrix;
uniform sampler2D albedo,relief,depthMap,emissiveMap;
uniform float clipHeight;
uniform bool water;
uniform sampler2D reflection;
uniform mat4 reflectedView;

float visibility(){
  if(!receive)return 1.;
  vec3 s=(lightMatrix*vec4(world,1.)).xyz*.5+.5;
  if(any(greaterThanEqual(s,vec3(1.)))||any(lessThanEqual(s,vec3(0.))))return 1.;
  vec2 stepSize=1./vec2(textureSize(depthMap,0));
  float count=0.;
  for(int i=-1;i<=1;i++)for(int j=-1;j<=1;j++)
    count+=step(s.z-shadowBias,texture(depthMap,s.xy+vec2(i,j)*stepSize).r);
  return count/9.;
}
void main(){
  if(world.y<clipHeight)discard;
  if(water){
    vec4 pixel=reflectedView*vec4(world,1.);
    vec3 reflectionColor=texture(reflection,pixel.xy/pixel.w*.5+.5).rgb;
    float edge=pow(1.-abs(normalize(cameraPosition-world).y),4.);
    frag=vec4(mix(sqrt(base),reflectionColor,.45+.5*edge),1.);return;
  }
  float vis=visibility();
  if(shadowOnly){frag=vec4(0.,0.,0.,alpha*(1.-vis));return;}
  vec3 c=base;
  c*=tint;
  float opacity=alpha;
  if(useMap){
    vec4 tex=texture(albedo,uv0*tile+offsetUV);
    c*=pow(tex.rgb,vec3(2.2));opacity*=tex.a;
  }
  if(lit){
    vec3 n=normalize(worldNormal);
    if(!gl_FrontFacing)n=-n;
    if(useBump){
      float h=texture(relief,uv0*bumpTile+bumpOffset).r*bumpHeight;
      vec3 a=dFdx(world),b=dFdy(world);
      vec3 u=cross(b,n),v=cross(n,a);
      float det=dot(a,u);
      if(abs(det)>1e-12)n=normalize(n-(u*dFdx(h)+v*dFdy(h))/det);
    }
    vec3 eye=normalize(cameraPosition-world);
    vec3 sum=c*(ambient+mix(ground,sky,.5+.5*dot(n,up)));
    float gloss=mix(128.,3.,roughness);
    for(int i=0;i<4;i++){
      if(i>=lightCount)break;
      vec3 l=lightDir[i],halfV=normalize(eye+l);
      vec3 spec=mix(vec3(.04),c,metalness)*pow(max(dot(n,halfV),0.),gloss)*(gloss+2.)*.125;
      sum+=(c*(1.-metalness)+spec)*max(0.,dot(l,n))*lightColor[i]*(i==0?vis:1.);
    }
    for(int i=0;i<12;i++){
      if(i>=localCount)break;
      vec3 v=localPosition[i]-world;
      float d=max(length(v),.001);
      float cut=falloff[i].x>0.?max(0.,1.-pow(d/falloff[i].x,4.)):1.;
      if(cone[i].x>=-1.)cut*=smoothstep(cone[i].x,cone[i].y,dot(-v/d,coneDirection[i]));
      sum+=c*localColor[i]*max(0.,dot(n,v/d))*cut*cut/pow(d,falloff[i].y);
    }
    vec3 glow=emission;
    if(useEmissionMap){
      vec3 texel=texture(emissiveMap,uv0*emissionTile+emissionOffset).rgb;
      glow*=emissionSRGB?pow(texel,vec3(2.2)):texel;
    }
    c=sum/3.14159265+glow;
    if(roomStrength>0.){
      vec3 r=reflect(-eye,n);
      float panels=pow(max(0.,r.y),mix(24.,1.,roughness))+pow(abs(r.x),mix(44.,3.,roughness))*.55;
      c+=roomStrength*(c*.18+mix(vec3(.12),base,metalness)*panels);
    }
  }
  float dist=length(cameraPosition-world);
  float fog=fogDensity>0.?1.-exp(-fogDensity*fogDensity*dist*dist):smoothstep(fogStart,fogEnd,dist);
  c=mix(c,fogColor,fog);
  if(tone>0)c*=exposure;
  if(tone==1)c=clamp(c*(2.51*c+.03)/(c*(2.43*c+.59)+.14),0.,1.);
  if(tone==2){float k=max(max(c.r,c.g),c.b);if(k>.8)c*=((1.-.04/(k-.6))/k);}
  frag=vec4(pow(max(c,vec3(0.)),vec3(1./2.2)),opacity);
}`;

// web/renderer.js
function compile(gl, vs, fs) {
  const program = gl.createProgram();
  try {
    for (const [kind, code] of [
      [gl.VERTEX_SHADER, vs],
      [gl.FRAGMENT_SHADER, fs]
    ]) {
      const shader = gl.createShader(kind);
      gl.shaderSource(shader, code);
      gl.compileShader(shader);
      const log = gl.getShaderInfoLog(shader), ok = gl.getShaderParameter(shader, gl.COMPILE_STATUS);
      gl.attachShader(program, shader);
      gl.deleteShader(shader);
      if (!ok) throw Error("MoonRend shader: " + log);
    }
    gl.linkProgram(program);
    if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(program));
    const uniforms = /* @__PURE__ */ new Map();
    for (let i = 0; i < gl.getProgramParameter(program, gl.ACTIVE_UNIFORMS); i++) {
      const { name, type } = gl.getActiveUniform(program, i);
      uniforms.set(name.replace(/\[0\]$/, ""), { loc: gl.getUniformLocation(program, name), type });
    }
    return { program, uniforms };
  } catch (e) {
    gl.deleteProgram(program);
    throw e;
  }
}
function lightSpace(light) {
  const { left: l, right: r, bottom: b, top: t, near: n, far: f } = light.shadow.camera;
  const m = new Matrix4().set(
    2 / (r - l),
    0,
    0,
    -(r + l) / (r - l),
    0,
    2 / (t - b),
    0,
    -(t + b) / (t - b),
    0,
    0,
    -2 / (f - n),
    -(f + n) / (f - n),
    0,
    0,
    0,
    1
  );
  return m.multiply(
    new Matrix4().lookAt(light.position, light.target.position, light.up).setPosition(light.position).invert()
  );
}
var WebGLRenderer = class {
  constructor({ canvas = document.createElement("canvas"), ...attrs } = {}) {
    this.gl = canvas.getContext("webgl2", { ...attrs, premultipliedAlpha: false });
    if (!this.gl) throw Error("WebGL 2 unavailable");
    this.domElement = canvas;
    this.info = { render: { calls: 0, triangles: 0 } };
    this.shadowMap = { enabled: false };
    this.ratio = 1;
    this.setClearColor(0, attrs.alpha ? 0 : 1);
    this.resources = /* @__PURE__ */ new Set();
    this.textures = /* @__PURE__ */ new WeakMap();
    this.buffers = /* @__PURE__ */ new WeakMap();
    this.instances = /* @__PURE__ */ new WeakMap();
    this.programs = /* @__PURE__ */ new Map();
    this.restore = () => this.clearResources();
    this.loss = (e) => e.preventDefault();
    canvas.addEventListener("webglcontextlost", this.loss);
    canvas.addEventListener("webglcontextrestored", this.restore);
  }
  getContext() {
    return this.gl;
  }
  getPixelRatio() {
    return this.ratio;
  }
  setPixelRatio(r) {
    this.ratio = r;
  }
  setClearColor(color, a = 1) {
    this.clearColor = new Color(color);
    this.alpha = a;
  }
  setDrawingBufferSize(w, h, ratio) {
    this.setPixelRatio(ratio);
    this.setSize(w, h, false);
  }
  setSize(w, h, css = true) {
    const c = this.domElement;
    const width = Math.max(1, Math.floor(w * this.ratio)), height = Math.max(1, Math.floor(h * this.ratio));
    if (c.width !== width) c.width = width;
    if (c.height !== height) c.height = height;
    if (css) {
      c.style.width = w + "px";
      c.style.height = h + "px";
    }
  }
  track(owner, fn) {
    const release = () => {
      fn();
      this.resources.delete(release);
      owner?.releases.delete(release);
    };
    owner?.releases.add(release);
    this.resources.add(release);
    return release;
  }
  clearResources() {
    for (const release of this.resources) release();
    for (const { program } of this.programs.values()) this.gl.deleteProgram(program);
    this.programs.clear();
  }
  dispose() {
    this.clearResources();
    this.domElement.removeEventListener("webglcontextlost", this.loss);
    this.domElement.removeEventListener("webglcontextrestored", this.restore);
  }
  forceContextLoss() {
    this.gl.getExtension("WEBGL_lose_context")?.loseContext();
  }
  bindBatch(o) {
    const gl = this.gl;
    let slots = this.instances.get(o);
    if (o.isInstancedMesh && !slots) {
      slots = [];
      this.instances.set(o, slots);
      this.track(o, () => {
        for (const b of slots) gl.deleteBuffer(b.id);
        this.instances.delete(o);
      });
    }
    for (let i = 0; i < 2; i++) {
      const attr = i ? o.instanceColor : o.instanceMatrix;
      if (attr) {
        if (!slots[i]) slots[i] = { id: gl.createBuffer() };
        const entry = slots[i];
        gl.bindBuffer(gl.ARRAY_BUFFER, entry.id);
        if (entry.version !== attr.version || entry.source !== attr.array) {
          gl.bufferData(gl.ARRAY_BUFFER, attr.array, gl.DYNAMIC_DRAW);
          entry.version = attr.version;
          entry.source = attr.array;
        }
      }
      for (let j = 0; j < (i ? 1 : 4); j++) {
        const loc = i ? 8 : 4 + j;
        if (attr) {
          gl.enableVertexAttribArray(loc);
          gl.vertexAttribPointer(loc, i ? 3 : 4, gl.FLOAT, false, i ? 12 : 64, j * 16);
          gl.vertexAttribDivisor(loc, 1);
        } else {
          gl.disableVertexAttribArray(loc);
          gl.vertexAttribDivisor(loc, 0);
        }
      }
    }
  }
  bindGeometry(g) {
    const gl = this.gl;
    let buffers = this.buffers.get(g);
    if (!buffers) {
      buffers = /* @__PURE__ */ new Map();
      this.buffers.set(g, buffers);
      this.track(g, () => {
        for (const { id } of buffers.values()) gl.deleteBuffer(id);
        this.buffers.delete(g);
      });
    }
    const bind = (a, slot) => {
      const type = slot === -1 ? gl.ELEMENT_ARRAY_BUFFER : gl.ARRAY_BUFFER;
      let record = buffers.get(slot);
      if (!record) {
        record = { id: gl.createBuffer() };
        buffers.set(slot, record);
      }
      gl.bindBuffer(type, record.id);
      if (record.version !== a.version || record.array !== a.array) {
        if (record.array === a.array) gl.bufferSubData(type, 0, a.array);
        else gl.bufferData(type, a.array, gl.DYNAMIC_DRAW);
        record.version = a.version;
        record.array = a.array;
      }
      if (slot >= 0) {
        gl.enableVertexAttribArray(slot);
        gl.vertexAttribPointer(slot, a.itemSize, gl.FLOAT, false, 0, 0);
      }
    };
    for (const [i, k] of ["position", "normal", "color", "uv"].entries()) {
      if (g.attributes[k]) bind(g.attributes[k], i);
      else gl.disableVertexAttribArray(i);
    }
    if (g.index) bind(g.index, -1);
  }
  bindTexture(tex, slot) {
    const gl = this.gl;
    gl.activeTexture(gl.TEXTURE0 + slot);
    if (!tex?.image?.width) {
      gl.bindTexture(gl.TEXTURE_2D, null);
      return;
    }
    let entry = this.textures.get(tex);
    if (!entry) {
      entry = { id: gl.createTexture() };
      this.textures.set(tex, entry);
      this.track(tex, () => {
        gl.deleteTexture(entry.id);
        this.textures.delete(tex);
      });
    }
    gl.bindTexture(gl.TEXTURE_2D, entry.id);
    if (entry.version === tex.version) return;
    gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, tex.flipY);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, tex.image);
    gl.texParameteri(
      gl.TEXTURE_2D,
      gl.TEXTURE_WRAP_S,
      tex.wrapS === RepeatWrapping ? gl.REPEAT : gl.CLAMP_TO_EDGE
    );
    gl.texParameteri(
      gl.TEXTURE_2D,
      gl.TEXTURE_WRAP_T,
      tex.wrapT === RepeatWrapping ? gl.REPEAT : gl.CLAMP_TO_EDGE
    );
    gl.generateMipmap(gl.TEXTURE_2D);
    entry.version = tex.version;
  }
  program(material, depth) {
    const gl = this.gl;
    const key = depth ? "depth" : material.custom ? material.vertexShader + "\n" + material.fragmentShader : "lit";
    if (!this.programs.has(key)) {
      let vs = vertex, fs = fragment;
      if (depth) {
        vs = depthVertex;
        fs = depthFragment;
      } else if (material.custom) {
        vs = vertexHead + material.vertexShader.replace(/\bvarying\b/g, "out");
        fs = fragmentHead + material.fragmentShader.replace(/\bvarying\b/g, "in").replace(/\btexture2D\b/g, "texture").replace(/\bgl_FragColor\b/g, "frag");
      }
      this.programs.set(key, compile(gl, vs, fs));
    }
    return this.programs.get(key);
  }
  shadowTarget(light) {
    const gl = this.gl;
    const width = light.shadow.mapSize.x, height = light.shadow.mapSize.y;
    if (this.depth?.sun === light && this.depth.width === width && this.depth.height === height) return;
    this.depth?.free();
    const id = gl.createTexture(), fb = gl.createFramebuffer();
    const free = this.track(light.shadow, () => {
      gl.deleteFramebuffer(fb);
      gl.deleteTexture(id);
      this.depth = null;
    });
    gl.bindTexture(gl.TEXTURE_2D, id);
    gl.texStorage2D(gl.TEXTURE_2D, 1, gl.DEPTH_COMPONENT24, width, height);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.NEAREST);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.NEAREST);
    gl.bindFramebuffer(gl.FRAMEBUFFER, fb);
    gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.TEXTURE_2D, id, 0);
    gl.drawBuffers([gl.NONE]);
    gl.readBuffer(gl.NONE);
    gl.bindTexture(gl.TEXTURE_2D, null);
    if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE) {
      free();
      throw Error("Depth attachment failed");
    }
    this.depth = { fb, id, width, height, free };
  }
  reflect(scene, camera, mirror) {
    const gl = this.gl;
    const { textureWidth: w, textureHeight: h } = mirror;
    if (!mirror.surface) {
      const fb = gl.createFramebuffer(), id = gl.createTexture(), z = gl.createRenderbuffer();
      gl.bindFramebuffer(gl.FRAMEBUFFER, fb);
      gl.bindTexture(gl.TEXTURE_2D, id);
      gl.texStorage2D(gl.TEXTURE_2D, 1, gl.RGBA8, w, h);
      gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
      gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, id, 0);
      gl.bindRenderbuffer(gl.RENDERBUFFER, z);
      gl.renderbufferStorage(gl.RENDERBUFFER, gl.DEPTH_COMPONENT24, w, h);
      gl.framebufferRenderbuffer(gl.FRAMEBUFFER, gl.DEPTH_ATTACHMENT, gl.RENDERBUFFER, z);
      gl.bindTexture(gl.TEXTURE_2D, null);
      mirror.surface = { fb, id, w, h };
      this.track(mirror.target, () => {
        gl.deleteFramebuffer(fb);
        gl.deleteRenderbuffer(z);
        gl.deleteTexture(id);
        mirror.surface = null;
      });
    }
    const height = mirror.matrixWorld.elements[13];
    const eye = new camera.constructor();
    eye.position.copy(camera.position);
    eye.position.y = 2 * height - eye.position.y;
    const dir = camera.getWorldDirection(new Vector3());
    dir.y *= -1;
    eye.up.setFromMatrixColumn(camera.matrixWorld, 1);
    eye.up.y *= -1;
    eye.lookAt(dir.add(eye.position));
    eye.projectionMatrix.copy(camera.projectionMatrix);
    eye.updateMatrixWorld();
    mirror.reflectedView = new Matrix4().multiplyMatrices(eye.projectionMatrix, eye.matrixWorldInverse);
    mirror.visible = false;
    try {
      this.render(scene, eye, { ...mirror.surface, height: height + mirror.clipBias });
    } finally {
      mirror.visible = true;
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    }
  }
  render(scene, camera, target = null) {
    const gl = this.gl;
    if (gl.isContextLost()) return;
    scene.updateMatrixWorld();
    camera.updateWorldMatrix(true, false);
    const list = [], lights = [];
    let hemi;
    const ambient = [0, 0, 0], points = [];
    scene.traverseVisible((o) => {
      if (o.sky) hemi = o;
      if (o.directional) lights.push(o);
      if (o.point && points.length < 12) points.push(o);
      if (o.ambient) o.color.toArray().forEach((v, i) => ambient[i] += v * o.intensity);
      if (!o.geometry?.attributes.position?.count) return;
      if (Array.isArray(o.material)) {
        for (const group of o.geometry.groups) {
          const m = o.material[group.materialIndex];
          if (m?.visible) list.push({ o, m, group });
        }
      } else if (o.material?.visible) list.push({ o, m: o.material });
    });
    if (!target) {
      for (const { o } of list) if (o.water) o.onBeforeRender(this, scene, camera);
    }
    lights.sort((a, b) => Number(!!b.castShadow) - Number(!!a.castShadow));
    const sun = lights[0], shadow = !target && this.shadowMap.enabled && sun?.castShadow && list.some(({ o }) => o.castShadow);
    const lightMatrix = shadow ? lightSpace(sun) : new Matrix4();
    const intensity = (c, k) => c ? c.clone().multiplyScalar(k).toArray() : [0, 0, 0];
    const fog = scene.fog;
    const common = {
      screenHeight: gl.drawingBufferHeight,
      clipHeight: target?.height ?? -1e25,
      reflection: 3,
      ambient,
      localCount: points.length,
      roomStrength: scene.studioLighting ? scene.environmentIntensity ?? 1 : 0,
      cone: points.flatMap(
        (p) => p.isSpotLight ? [Math.cos(p.angle), Math.cos(p.angle * (1 - p.penumbra)) + 1e-5] : [-2, 0]
      ),
      coneDirection: points.flatMap(
        (p) => p.isSpotLight ? p.target.getWorldPosition(new Vector3()).sub(p.getWorldPosition(new Vector3())).normalize().toArray() : [0, 0, 0]
      ),
      localPosition: points.flatMap((p) => new Vector3().setFromMatrixPosition(p.matrixWorld).toArray()),
      localColor: points.flatMap((p) => intensity(p.color, p.intensity)),
      falloff: points.flatMap((p) => [p.distance, p.decay]),
      tone: this.toneMapping ?? 0,
      exposure: this.toneMappingExposure ?? 1,
      projectionMatrix: camera.projectionMatrix,
      viewMatrix: camera.matrixWorldInverse,
      cameraPosition: camera.position,
      sky: intensity(hemi?.sky, hemi?.intensity),
      ground: intensity(hemi?.ground, hemi?.intensity),
      up: hemi?.position.clone().normalize() || new Vector3(0, 1, 0),
      lightCount: Math.min(lights.length, 4),
      lightDir: lights.slice(0, 4).flatMap((l) => l.position.clone().sub(l.target.position).normalize().toArray()),
      lightColor: lights.slice(0, 4).flatMap((l) => intensity(l.color, l.intensity)),
      lightMatrix,
      shadowBias: 35e-5 + (sun?.shadow.bias || 0) + (sun?.shadow.normalBias || 0) / (sun?.shadow.camera.far || 1),
      fogColor: fog?.color || [0, 0, 0],
      fogStart: fog?.near ?? 1e15,
      fogEnd: fog?.far ?? 2e15,
      fogDensity: fog?.density || 0
    };
    const stats = this.info.render;
    stats.calls = stats.triangles = 0;
    const mv = new Matrix4();
    let current;
    const set = (name, value) => {
      const u = current.uniforms.get(name);
      if (!u) return;
      const p = u.loc;
      switch (u.type) {
        case gl.FLOAT_MAT4:
          gl.uniformMatrix4fv(p, false, value.elements);
          break;
        case gl.FLOAT_VEC3: {
          const a = value.toArray?.() || value;
          if (a.length) gl.uniform3fv(p, a);
          break;
        }
        case gl.FLOAT_VEC2:
          if (value.length !== 0) gl.uniform2fv(p, value.toArray?.() || value);
          break;
        case gl.FLOAT:
          gl.uniform1f(p, value);
          break;
        default:
          gl.uniform1i(p, Number(value) || 0);
      }
    };
    const draw = ({ o, m, group }, depth) => {
      const g = o.geometry, pr = this.program(m, depth);
      if (pr !== current) {
        current = pr;
        gl.useProgram(pr.program);
        for (const [key, v] of Object.entries(common)) set(key, v);
        set("albedo", 0);
        set("relief", 1);
        set("depthMap", 2);
        set("emissiveMap", 4);
      }
      if (o.isSprite) {
        const pos = new Vector3().setFromMatrixPosition(o.matrixWorld);
        const scale = new Vector3(
          new Vector3().setFromMatrixColumn(o.matrixWorld, 0).length(),
          new Vector3().setFromMatrixColumn(o.matrixWorld, 1).length(),
          1
        );
        pos.addScaledVector(
          new Vector3().setFromMatrixColumn(camera.matrixWorld, 0),
          (0.5 - o.center.x) * scale.x
        );
        pos.addScaledVector(
          new Vector3().setFromMatrixColumn(camera.matrixWorld, 1),
          (0.5 - o.center.y) * scale.y
        );
        set("modelMatrix", new Matrix4().compose(pos, camera.quaternion, scale));
      } else set("modelMatrix", o.matrixWorld);
      set("instanced", o.isInstancedMesh);
      set("instanceColor", !!o.instanceColor);
      if (!depth) {
        if (m.depthTest) gl.enable(gl.DEPTH_TEST);
        else gl.disable(gl.DEPTH_TEST);
        gl.depthMask(m.depthWrite);
        gl.colorMask(m.colorWrite, m.colorWrite, m.colorWrite, m.colorWrite);
        if (m.transparent) {
          gl.enable(gl.BLEND);
          gl.blendFuncSeparate(
            gl.SRC_ALPHA,
            m.blending === 2 ? gl.ONE : gl.ONE_MINUS_SRC_ALPHA,
            gl.ONE,
            gl.ONE_MINUS_SRC_ALPHA
          );
        } else gl.disable(gl.BLEND);
        if (m.side === DoubleSide) gl.disable(gl.CULL_FACE);
        else {
          gl.enable(gl.CULL_FACE);
          gl.cullFace(m.side === BackSide ? gl.FRONT : gl.BACK);
        }
        if (m.custom) {
          set("modelViewMatrix", mv.multiplyMatrices(camera.matrixWorldInverse, o.matrixWorld));
          let slot = 3;
          for (const [name, { value }] of Object.entries(m.uniforms || {})) {
            if (value?.isTexture) {
              this.bindTexture(value, slot);
              set(name, slot++);
            } else set(name, value);
          }
        } else {
          set("water", o.water);
          if (o.water && !target) {
            gl.activeTexture(gl.TEXTURE3);
            gl.bindTexture(gl.TEXTURE_2D, o.surface.id);
            set("reflectedView", o.reflectedView);
          }
          set("base", m.color);
          set("alpha", m.opacity);
          set("lit", m.lit);
          set("useColor", m.vertexColors);
          set("roughness", m.roughness ?? 1);
          set("metalness", m.metalness ?? 0);
          set("emission", intensity(m.emissive, m.emissiveIntensity));
          set("shadowOnly", m.isShadow);
          set("receive", shadow && o.receiveShadow);
          set("useMap", !!m.map?.image?.width);
          set("useBump", !!m.bumpMap?.image?.width);
          set("useEmissionMap", !!m.emissiveMap?.image?.width);
          if (m.map) {
            this.bindTexture(m.map, 0);
            set("tile", m.map.repeat);
            set("offsetUV", m.map.offset);
          }
          if (m.bumpMap) {
            this.bindTexture(m.bumpMap, 1);
            set("bumpTile", m.bumpMap.repeat);
            set("bumpOffset", m.bumpMap.offset);
            set("bumpHeight", m.bumpScale ?? 1);
          }
          if (m.emissiveMap) {
            this.bindTexture(m.emissiveMap, 4);
            set("emissionTile", m.emissiveMap.repeat);
            set("emissionOffset", m.emissiveMap.offset);
            set("emissionSRGB", m.emissiveMap.colorSpace === "srgb");
          }
        }
      }
      this.bindGeometry(g);
      this.bindBatch(o);
      const mode = gl[o.mode || "TRIANGLES"], count = group?.count ?? g.index?.count ?? g.attributes.position.count;
      const start = group?.start ?? 0;
      const instances = o.isInstancedMesh ? o.count : 1;
      if (g.index)
        gl.drawElementsInstanced(
          mode,
          count,
          g.index.array instanceof Uint16Array ? gl.UNSIGNED_SHORT : gl.UNSIGNED_INT,
          start * g.index.array.BYTES_PER_ELEMENT,
          instances
        );
      else gl.drawArraysInstanced(mode, start, count, instances);
      if (!depth) {
        stats.calls++;
        if (mode === gl.TRIANGLES) stats.triangles += count / 3 * instances;
      }
    };
    gl.depthMask(true);
    gl.depthFunc(gl.LEQUAL);
    gl.enable(gl.DEPTH_TEST);
    gl.colorMask(true, true, true, true);
    gl.disable(gl.CULL_FACE);
    if (shadow) {
      gl.activeTexture(gl.TEXTURE2);
      this.shadowTarget(sun);
      if (this.shadowMap.autoUpdate !== false || this.shadowMap.needsUpdate || this.depth.sun !== sun) {
        gl.bindFramebuffer(gl.FRAMEBUFFER, this.depth.fb);
        gl.viewport(0, 0, this.depth.width, this.depth.height);
        gl.clear(gl.DEPTH_BUFFER_BIT);
        for (const entry of list) if (entry.o.castShadow) draw(entry, true);
        gl.bindFramebuffer(gl.FRAMEBUFFER, null);
        this.depth.sun = sun;
        this.shadowMap.needsUpdate = false;
      }
      gl.activeTexture(gl.TEXTURE2);
      gl.bindTexture(gl.TEXTURE_2D, this.depth.id);
    }
    if (target) {
      gl.activeTexture(gl.TEXTURE3);
      gl.bindTexture(gl.TEXTURE_2D, null);
      gl.bindFramebuffer(gl.FRAMEBUFFER, target.fb);
    }
    gl.viewport(0, 0, target?.w ?? gl.drawingBufferWidth, target?.h ?? gl.drawingBufferHeight);
    const bg = scene.background || this.clearColor;
    gl.clearColor(...bg.toArray().map((c) => c ** (1 / 2.2)), scene.background ? 1 : this.alpha);
    gl.clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT);
    list.sort(
      (a, b) => Number(!!a.m.transparent) - Number(!!b.m.transparent) || a.o.renderOrder - b.o.renderOrder
    );
    for (const entry of list) draw(entry, false);
  }
};

// web/controls.js
var OrbitControls = class extends EventTarget {
  constructor(camera, element) {
    super();
    Object.assign(this, {
      object: camera,
      domElement: element,
      target: new Vector3(),
      enabled: true,
      enablePan: true,
      enableZoom: true,
      enableRotate: true,
      minDistance: 0,
      maxDistance: Infinity,
      minPolarAngle: 0,
      maxPolarAngle: Math.PI,
      autoRotateSpeed: 2,
      rotateSpeed: 1,
      zoomSpeed: 1,
      panSpeed: 1,
      dampingFactor: 0.08
    });
    this.abort = new AbortController();
    this.mouseButtons = { LEFT: 0, RIGHT: 2 };
    this.touches = { ONE: 0 };
    this.oldTouch = element.style.touchAction;
    element.style.touchAction = "none";
    this.drag = /* @__PURE__ */ new Map();
    this.theta = this.phi = this.zoom = 0;
    this.shift = new Vector3();
    const on = (key, fn) => element.addEventListener(key, fn, { signal: this.abort.signal, passive: false });
    on("pointerdown", (e) => {
      if (!this.enabled) return;
      element.setPointerCapture(e.pointerId);
      this.drag.set(e.pointerId, e);
      this.dispatchEvent(new Event("start"));
    });
    const release = (e) => {
      if (this.drag.delete(e.pointerId) && !this.drag.size) this.dispatchEvent(new Event("end"));
    };
    on("lostpointercapture", release);
    on("pointercancel", release);
    on("pointerup", release);
    on("contextmenu", (e) => {
      if (this.enabled) e.preventDefault();
    });
    on("pointermove", (e) => {
      const prev = this.drag.get(e.pointerId);
      if (!prev || !this.enabled) return;
      const dx = e.clientX - prev.clientX, dy = e.clientY - prev.clientY;
      const h = Math.max(1, element.clientHeight);
      const other = [...this.drag.values()].find((v) => v !== prev);
      this.drag.set(e.pointerId, e);
      if (other && this.enableZoom) {
        const span = (p) => Math.max(1, Math.hypot(p.clientX - other.clientX, p.clientY - other.clientY));
        this.zoom += Math.log(span(prev) / span(e)) * this.zoomSpeed;
      }
      const action = e.pointerType === "touch" ? this.touches.ONE : prev.button === 2 ? this.mouseButtons.RIGHT : this.mouseButtons.LEFT;
      if (other || action === 2 || e.shiftKey) {
        if (this.enablePan) {
          const extent = camera.isOrthographicCamera ? (camera.top - camera.bottom) / 2 : camera.position.distanceTo(this.target) * Math.tan(camera.fov * Math.PI / 360);
          const size = extent * this.panSpeed * (other ? 1 : 2) / (h * camera.zoom);
          const basis = new Vector3();
          this.shift.addScaledVector(basis.setFromMatrixColumn(camera.matrixWorld, 0), -dx * size).addScaledVector(basis.setFromMatrixColumn(camera.matrixWorld, 1), dy * size);
        }
      } else if (this.enableRotate) {
        this.theta -= dx * 2 * Math.PI * this.rotateSpeed / h;
        this.phi -= dy * 2 * Math.PI * this.rotateSpeed / h;
      }
      this.update();
    });
    on("wheel", (e) => {
      if (!this.enabled || !this.enableZoom) return;
      e.preventDefault();
      this.zoom += clamp(e.deltaY * (e.deltaMode === 1 ? 0.03 : 1e-3), -1, 1) * this.zoomSpeed;
      this.update();
    });
  }
  update(dt = 1 / 60) {
    const c = this.object;
    const q = new Quaternion().setFromUnitVectors(c.up, new Vector3(0, 1, 0));
    const s = new Spherical().setFromVector3(c.position.clone().sub(this.target).applyQuaternion(q));
    const t = this.enableDamping ? this.dampingFactor : 1;
    const projected = c.isOrthographicCamera && this.zoom !== 0;
    if (projected) {
      c.zoom = clamp(c.zoom * Math.exp(-this.zoom), this.minZoom ?? 1e-5, this.maxZoom ?? Infinity);
      this.zoom = 0;
      c.updateProjectionMatrix();
    }
    if (this.autoRotate && !this.drag.size) s.theta -= dt * this.autoRotateSpeed * Math.PI / 30;
    s.theta += this.theta * t;
    s.phi = clamp(
      s.phi + this.phi * t,
      Math.max(1e-6, this.minPolarAngle),
      Math.min(Math.PI - 1e-6, this.maxPolarAngle)
    );
    s.radius = clamp(s.radius * Math.exp(this.zoom), Math.max(1e-6, this.minDistance), this.maxDistance);
    this.target.addScaledVector(this.shift, t);
    this.shift.multiplyScalar(1 - t);
    this.theta *= 1 - t;
    this.phi *= 1 - t;
    this.zoom = 0;
    c.position.setFromSpherical(s).applyQuaternion(q.invert()).add(this.target);
    c.lookAt(this.target);
    c.updateMatrixWorld();
    const changed = projected || !this.last || this.last.distanceToSquared(c.position) + this.focus.distanceToSquared(this.target) > 1e-14;
    if (changed) {
      this.last = c.position.clone();
      this.focus = this.target.clone();
      this.dispatchEvent(new Event("change"));
    }
    return changed;
  }
  dispose() {
    this.abort.abort();
    this.domElement.style.touchAction = this.oldTouch;
    this.drag.clear();
  }
  listenToKeyEvents(element) {
    element.addEventListener(
      "keydown",
      (e) => {
        if (!this.enabled || !this.enablePan) return;
        const dir = { ArrowLeft: [0, -1], ArrowRight: [0, 1], ArrowUp: [1, 1], ArrowDown: [1, -1] }[e.key];
        if (!dir) return;
        e.preventDefault();
        this.shift.addScaledVector(
          new Vector3().setFromMatrixColumn(this.object.matrixWorld, dir[0]),
          dir[1] * 0.03 * this.object.position.distanceTo(this.target)
        );
        this.update();
      },
      { signal: this.abort.signal }
    );
  }
};
var MOUSE = { ROTATE: 0, PAN: 2 };
var TOUCH = { ROTATE: 0, PAN: 2 };

// web/import.js
function triangles(xyz) {
  if (!xyz.length || xyz.length % 9) throw Error("Missing or incomplete triangles");
  const g = new BufferGeometry().setAttribute("position", new Float32BufferAttribute(xyz, 3));
  g.computeVertexNormals();
  return g;
}
var STLLoader = class {
  parse(bytes) {
    const view = new DataView(bytes);
    const n = bytes.byteLength >= 84 ? view.getUint32(80, true) : 0;
    if (n && 84 + n * 50 === bytes.byteLength) {
      const p2 = new Float32Array(n * 9);
      for (let i = 0; i < n; i++)
        for (let j = 0; j < 9; j++) p2[i * 9 + j] = view.getFloat32(96 + i * 50 + j * 4, true);
      return triangles(p2);
    }
    const text = new TextDecoder("utf8", { fatal: true }).decode(bytes);
    if (!/^\s*solid\b/i.test(text)) throw Error("Invalid STL");
    const p = [];
    for (const line of text.split(/\r?\n/)) {
      const row = line.trim().split(/\s+/);
      if (row[0]?.toLowerCase() !== "vertex") continue;
      if (row.length !== 4) throw Error("Malformed STL vertex");
      p.push(+row[1], +row[2], +row[3]);
    }
    return triangles(p);
  }
};
var OBJLoader = class {
  parse(text) {
    const vertices = [], group = new Group();
    let p = [], name = "", count = 0;
    function flush() {
      if (!p.length) return;
      const mesh = new Mesh(triangles(p), new MeshStandardMaterial());
      mesh.name = name;
      group.add(mesh);
      p = [];
    }
    for (const line of text.split(/\r?\n/)) {
      const [cmd, ...args] = line.split("#", 1)[0].trim().split(/\s+/);
      if (cmd === "v") {
        if (args.length < 3) throw Error("Malformed OBJ vertex");
        vertices.push(args.slice(0, 3).map(Number));
      } else if (cmd === "g" || cmd === "o") {
        flush();
        name = args.join(" ");
      } else if (cmd === "f") {
        if (args.length < 3) throw Error("Malformed OBJ face");
        const ring = args.map((arg) => {
          const i = Number(arg.split("/", 1)[0]);
          const v = vertices[i < 0 ? vertices.length + i : i - 1];
          if (!Number.isInteger(i) || !v) throw RangeError("Invalid OBJ vertex index");
          return v;
        });
        count += 3 * (ring.length - 2);
        if (count > 15e5) throw RangeError("OBJ vertex budget exceeded");
        for (let k = 2; k < ring.length; k++) p.push(...ring[0], ...ring[k - 1], ...ring[k]);
      }
    }
    flush();
    return group;
  }
};

// web/gizmo.js
var axes = [new Vector3(1, 0, 0), new Vector3(0, 1, 0), new Vector3(0, 0, 1)];
var colors = [15092541, 2796136, 3377644];
var position = (v, camera, box) => {
  const p = v.clone().project(camera);
  return [box.left + (p.x + 1) * box.width * 0.5, box.top + (1 - p.y) * box.height * 0.5];
};
function closest([a, b], [c, d], x, y) {
  const dx = c - a, dy = d - b, t = clamp(((x - a) * dx + (y - b) * dy) / (dx * dx + dy * dy || 1), 0, 1);
  return Math.hypot(x - a - t * dx, y - b - t * dy);
}
var TransformControls = class extends EventTarget {
  constructor(camera, element) {
    super();
    this.camera = camera;
    this.element = element;
    this.enabled = true;
    this.size = 1;
    this.space = "world";
    this.mode = "translate";
    this.abort = new AbortController();
    this.helper = new Group();
    const update = this.helper.updateWorldMatrix.bind(this.helper);
    this.helper.updateWorldMatrix = (p, c) => {
      this.sync();
      update(p, c);
    };
    const on = (type, fn) => element.addEventListener(type, fn, { capture: true, signal: this.abort.signal });
    on("pointerdown", (e) => this.begin(e));
    on("pointermove", (e) => this.move(e));
    for (const key of ["pointerup", "pointercancel", "lostpointercapture"])
      on(key, (e) => {
        if (this.dragging && this.active.id === e.pointerId) {
          this.change(false);
          this.active = null;
        }
      });
    this.setMode("translate");
  }
  change(v) {
    this.dragging = v;
    this.dispatchEvent(Object.assign(new Event("dragging-changed"), { value: v }));
  }
  sync() {
    if (!this.object) return;
    this.helper.position.copy(this.object.position);
    if (this.space === "local") this.helper.quaternion.copy(this.object.quaternion);
    else this.helper.quaternion.set(0, 0, 0, 1);
    const h = this.camera.position.distanceTo(this.object.position) * 2 * Math.tan(this.camera.fov * Math.PI / 360) / this.camera.zoom;
    this.length = this.size * h * 0.2;
    this.helper.scale.setScalar(this.length);
  }
  setMode(mode) {
    this.mode = mode;
    this.helper.traverse((o) => {
      o.geometry?.dispose();
      o.material?.dispose();
    });
    this.helper.clear();
    this.paths = axes.map((axis, i) => {
      const points = [];
      const config = { color: colors[i], depthTest: false, depthWrite: false, transparent: true };
      if (mode === "translate") {
        points.push(axis.clone().multiplyScalar(0.08), axis);
        const tip = new Mesh(new CylinderGeometry(0, 0.05, 0.22, 12), new MeshBasicMaterial(config));
        tip.quaternion.setFromUnitVectors(axes[1], axis);
        tip.position.copy(axis).multiplyScalar(0.9);
        tip.renderOrder = 999;
        this.helper.add(tip);
      } else {
        for (let j = 0; j <= 64; j++)
          points.push(axes[(i + 1) % 3].clone().applyAxisAngle(axis, j * Math.PI / 32));
      }
      const line = new Line(new BufferGeometry().setFromPoints(points), new LineBasicMaterial(config));
      line.renderOrder = 999;
      this.helper.add(line);
      return points;
    });
  }
  setSpace(space) {
    this.space = space;
  }
  getHelper() {
    return this.helper;
  }
  attach(object) {
    this.object = object;
    this.helper.visible = true;
    this.sync();
  }
  detach() {
    if (this.dragging) this.change(false);
    this.object = null;
    this.helper.visible = false;
  }
  begin(e) {
    if (!this.enabled || !this.object || !this.helper.visible || e.button !== 0) return;
    this.sync();
    const box = this.element.getBoundingClientRect(), c = this.camera, start = this.object.position.clone();
    const world = (v) => v.clone().applyQuaternion(this.helper.quaternion).multiplyScalar(this.length).add(start);
    const point = (v) => position(world(v), c, box);
    let best = 10, active = null;
    for (const [i, path] of this.paths.entries()) {
      let p = point(path[0]);
      for (let j = 1; j < path.length; j++) {
        const q = point(path[j]), d = closest(p, q, e.clientX, e.clientY);
        if (d < best) {
          const dx = q[0] - p[0], dy = q[1] - p[1], den = dx * dx + dy * dy;
          if (den > 1e-5) {
            const scale = this.mode === "translate" ? 0.92 * this.length : Math.PI / 32;
            active = { axis: axes[i], dx: dx * scale / den, dy: dy * scale / den };
            best = d;
          }
        }
        p = q;
      }
    }
    if (!active) return;
    e.stopImmediatePropagation();
    this.active = {
      ...active,
      id: e.pointerId,
      start,
      rotation: this.object.quaternion.clone(),
      x: e.clientX,
      y: e.clientY
    };
    this.element.setPointerCapture(e.pointerId);
    this.change(true);
  }
  move(e) {
    const a = this.active;
    if (!this.enabled || !this.dragging || a.id !== e.pointerId) return;
    const delta = (e.clientX - a.x) * a.dx + (e.clientY - a.y) * a.dy;
    if (this.mode === "translate") {
      const axis = this.space === "local" ? a.axis.clone().applyQuaternion(a.rotation) : a.axis;
      this.object.position.copy(a.start).addScaledVector(axis, delta);
    } else {
      const q = new Quaternion().setFromAxisAngle(a.axis, delta);
      this.object.quaternion.copy(a.rotation);
      if (this.space === "local") this.object.quaternion.multiply(q);
      else this.object.quaternion.premultiply(q);
    }
    this.object.updateMatrixWorld();
    this.sync();
    this.dispatchEvent(new Event("objectChange"));
  }
  dispose() {
    this.abort.abort();
    this.detach();
    this.helper.traverse((o) => {
      o.geometry?.dispose();
      o.material?.dispose();
    });
    this.helper.removeFromParent();
  }
};

// web/watt-curves.js
var tau = 2 * Math.PI;
var Curve = class {
  getPointAt(t, target) {
    return this.getPoint(t, target);
  }
  getTangent(t, target = new Vector3()) {
    return target.subVectors(this.getPoint(Math.min(t + 1e-4, 1)), this.getPoint(Math.max(t - 1e-4, 0))).normalize();
  }
  getPoints(count = 5) {
    return Array.from({ length: count + 1 }, (_, i) => this.getPoint(i / count));
  }
};
var LineCurve3 = class extends Curve {
  constructor(a, b) {
    super();
    this.start = a;
    this.end = b;
  }
  getPoint(t, target = new Vector3()) {
    return target.lerpVectors(this.start, this.end, t);
  }
  getLength() {
    return this.start.distanceTo(this.end);
  }
};
var CurvePath = class extends Curve {
  curves = [];
  lengths = [];
  add(curve) {
    this.lengths.push(this.getLength() + curve.getLength());
    this.curves.push(curve);
    return this;
  }
  getLength() {
    return this.lengths.at(-1) || 0;
  }
  getPoint(t, target = new Vector3()) {
    if (!this.curves.length) throw RangeError("Empty curve path");
    const distance = clamp(t, 0, 1) * this.getLength();
    const i = this.lengths.findIndex((d) => d >= distance);
    const from = this.lengths[i - 1] || 0;
    return this.curves[i].getPointAt((distance - from) / (this.lengths[i] - from || 1), target);
  }
};
var CatmullRomCurve3 = class extends Curve {
  constructor(points, closed = false) {
    super();
    if (points.length < 2) throw RangeError("A curve needs two points");
    this.points = points;
    this.closed = closed;
  }
  getPoint(t, target = new Vector3()) {
    const p = this.points, n = p.length, segments = this.closed ? n : n - 1;
    const f = clamp(t, 0, 1) * segments, i = Math.min(Math.floor(f), segments - 1);
    const a = p[i], b = p[(i + 1) % n];
    const prev = i || this.closed ? p[(i + n - 1) % n] : a.clone().multiplyScalar(2).sub(b);
    const next = i + 2 < n || this.closed ? p[(i + 2) % n] : b.clone().multiplyScalar(2).sub(a);
    const gap = (u2, v2) => Math.max(1e-5, Math.sqrt(u2.distanceTo(v2)));
    const l = gap(prev, a), m = gap(a, b), r = gap(b, next);
    const u = f - i, v = 1 - u;
    const delta = b.clone().sub(a);
    const start = a.clone().sub(prev).multiplyScalar(m * m / l).addScaledVector(delta, l).divideScalar(l + m);
    const end = next.clone().sub(b).multiplyScalar(m * m / r).addScaledVector(delta, r).divideScalar(m + r);
    return target.copy(a).addScaledVector(delta, u * u * (3 - 2 * u)).addScaledVector(start, u * v * v).addScaledVector(end, -u * u * v);
  }
  getLength() {
    const p = this.getPoints(this.points.length * 12);
    return p.slice(1).reduce((total, v, i) => total + v.distanceTo(p[i]), 0);
  }
};
function surface(mesh, p, n, uv, idx) {
  mesh.setAttribute("position", new Float32BufferAttribute(p, 3));
  mesh.setAttribute("normal", new Float32BufferAttribute(n, 3));
  mesh.setAttribute("uv", new Float32BufferAttribute(uv, 2));
  mesh.setIndex(idx);
}
var TubeGeometry = class extends BufferGeometry {
  constructor(path, segments = 64, radius = 1, sides = 8, closed = false) {
    super();
    const p = [], n = [], uv = [], idx = [];
    let radial;
    for (let i = 0; i <= segments; i++) {
      const t = closed && i === segments ? 0 : i / segments;
      const center = path.getPointAt(t), tangent = path.getTangent(t);
      if (!tangent.lengthSq()) tangent.set(0, 0, 1);
      if (!radial || Math.abs(radial.dot(tangent)) > 0.9999)
        radial = Math.abs(tangent.x) < 0.8 ? new Vector3(1, 0, 0) : new Vector3(0, 1, 0);
      radial.addScaledVector(tangent, -radial.dot(tangent)).normalize();
      const side = tangent.clone().cross(radial);
      for (let j = 0; j <= sides; j++) {
        const a = tau * j / sides;
        const normal = radial.clone().multiplyScalar(Math.cos(a)).addScaledVector(side, Math.sin(a));
        const k = p.length / 3, prev = k - sides - 1;
        p.push(...center.clone().addScaledVector(normal, radius).toArray());
        n.push(...normal.toArray());
        uv.push(i / segments, j / sides);
        if (i && j) idx.push(prev - 1, prev, k, prev - 1, k, k - 1);
      }
    }
    surface(this, p, n, uv, idx);
  }
};
var TorusGeometry = class extends BufferGeometry {
  constructor(radius = 1, tube = 0.4, radialSegments = 12, tubularSegments = 48, arc = tau) {
    super();
    const p = [], n = [], uv = [], idx = [];
    for (let i = 0; i <= tubularSegments; i++) {
      const angle = arc * i / tubularSegments, x = Math.cos(angle), y = Math.sin(angle);
      for (let j = 0; j <= radialSegments; j++) {
        const a = tau * j / radialSegments, c = Math.cos(a), s = Math.sin(a), r = radius + tube * c;
        const k = p.length / 3, prev = k - radialSegments - 1;
        p.push(r * x, r * y, tube * s);
        n.push(x * c, y * c, s);
        uv.push(i / tubularSegments, j / radialSegments);
        if (i && j) idx.push(prev - 1, k - 1, k, prev - 1, k, prev);
      }
    }
    surface(this, p, n, uv, idx);
  }
};
var RoundedBoxGeometry = class extends BufferGeometry {
  constructor(width = 1, height = 1, depth = 1, segments = 2, radius = 0.1) {
    super();
    const p = [], n = [], uv = [], idx = [], half = [width / 2, height / 2, depth / 2];
    const r = clamp(radius, 0, Math.min(...half)), core = half.map((h) => h - r);
    const cuts = Math.max(1, Math.floor(segments)), end = 2 * cuts + 1;
    const coord = (axis, i) => i <= cuts ? -half[axis] + r * i / cuts : half[axis] - r * (end - i) / cuts;
    for (let axis = 0; axis < 3; axis++)
      for (const sign of [-1, 1]) {
        const u = (axis + 1) % 3, v = (axis + 2) % 3;
        for (let j = 0; j <= end; j++)
          for (let i = 0; i <= end; i++) {
            const point = [0, 0, 0], k = p.length / 3, prev = k - end - 1;
            point[axis] = half[axis] * sign;
            point[u] = coord(u, i) * sign;
            point[v] = coord(v, j);
            const anchor = point.map((x, a) => clamp(x, -core[a], core[a]));
            const delta = point.map((x, a) => x - anchor[a]), length = Math.hypot(...delta);
            if (!length) delta[axis] = sign;
            for (let a = 0; a < 3; a++) {
              const normal = delta[a] / (length || 1);
              p.push(anchor[a] + normal * r);
              n.push(normal);
            }
            uv.push(i / end, j / end);
            if (i && j) idx.push(prev - 1, prev, k, prev - 1, k, k - 1);
          }
      }
    surface(this, p, n, uv, idx);
  }
};

// web/watt-geometry.js
var tau2 = 2 * Math.PI;
var Path = class {
  constructor(points = []) {
    this.commands = points.map(({ x, y }) => ({ x, y }));
  }
  moveTo(x, y) {
    this.commands = [{ x, y }];
    return this;
  }
  lineTo(x, y) {
    this.commands.push({ x, y });
    return this;
  }
  quadraticCurveTo(cx, cy, x, y) {
    this.commands.push({ cx, cy, x, y });
    return this;
  }
  absarc(x, y, r, a, b, clockwise = false) {
    let span = b - a;
    if (clockwise && span > 0) span = span >= tau2 ? -tau2 : span - tau2;
    if (!clockwise && span < 0) span = span <= -tau2 ? tau2 : span + tau2;
    this.commands.push({ x, y, r, a, span });
    return this;
  }
  closePath() {
    this.closed = true;
    return this;
  }
  getPoints(steps = 12) {
    const points = [];
    const append = (x, y) => {
      const p = new Vector2(x, y);
      if (!points.length || p.distanceTo(points.at(-1)) > 1e-10) points.push(p);
    };
    for (const { x, y, r, a, span, cx, cy } of this.commands) {
      if (r !== void 0) {
        const count = Math.max(2, Math.ceil(steps * Math.abs(span) / Math.PI));
        for (let i = 0; i <= count; i++) {
          const angle = a + span * i / count;
          append(x + r * Math.cos(angle), y + r * Math.sin(angle));
        }
      } else if (cx !== void 0) {
        const origin = points.at(-1);
        for (let i = 1; i <= steps; i++) {
          const t = i / steps, u = 1 - t;
          append(u * u * origin.x + 2 * t * u * cx + t * t * x, u * u * origin.y + 2 * t * u * cy + t * t * y);
        }
      } else append(x, y);
    }
    if (this.closed && points.length) append(points[0].x, points[0].y);
    return points;
  }
};
var Shape = class extends Path {
  holes = [];
};
function build(mesh, shape, depth, segments) {
  const edges = [], levels = /* @__PURE__ */ new Set(), p = [], idx = [], uv = [];
  const quad = (a, b, c, d, reverse = false) => {
    const k = p.length / 3;
    for (const [x, y, z] of [a, b, c, d]) {
      p.push(x, y, z);
      uv.push(x, y);
    }
    if (reverse) idx.push(k, k + 2, k + 1, k, k + 3, k + 2);
    else idx.push(k, k + 1, k + 2, k, k + 2, k + 3);
  };
  for (const [ring, outline] of [shape, ...shape.holes].entries()) {
    const points = outline.getPoints(segments);
    while (points.length > 1 && points[0].distanceTo(points.at(-1)) < 1e-10) points.pop();
    if (points.length < 3) continue;
    const area = points.reduce((sum, a, i) => {
      const b = points[(i + 1) % points.length];
      return sum + a.x * b.y - a.y * b.x;
    }, 0);
    if (area < 0 === (ring === 0)) points.reverse();
    points.forEach((a, i) => {
      const b = points[(i + 1) % points.length];
      levels.add(a.y);
      if (Math.abs(b.y - a.y) > 1e-10)
        edges.push({
          lo: Math.min(a.y, b.y),
          hi: Math.max(a.y, b.y),
          at: (y) => a.x + (y - a.y) * (b.x - a.x) / (b.y - a.y)
        });
      if (depth > 0) quad([a.x, a.y, 0], [b.x, b.y, 0], [b.x, b.y, depth], [a.x, a.y, depth]);
    });
  }
  const walls = idx.length;
  const heights = [...levels].sort((a, b) => a - b);
  for (let i = 1; i < heights.length; i++) {
    const y = heights[i - 1], top = heights[i], mid = (y + top) / 2;
    if (top - y < 1e-10) continue;
    const active = edges.filter((e) => e.lo <= mid && e.hi > mid).sort((a, b) => a.at(mid) - b.at(mid));
    for (let j = 0; j + 1 < active.length; j += 2) {
      const left = active[j], right = active[j + 1];
      const cap = (z, flip) => quad([left.at(y), y, z], [right.at(y), y, z], [right.at(top), top, z], [left.at(top), top, z], flip);
      cap(depth, false);
      if (depth > 0) cap(0, true);
    }
  }
  mesh.setAttribute("position", new Float32BufferAttribute(p, 3));
  mesh.setAttribute("uv", new Float32BufferAttribute(uv, 2));
  mesh.setIndex(idx);
  if (walls) mesh.addGroup(0, walls, 1);
  if (idx.length > walls) mesh.addGroup(walls, idx.length - walls, 0);
  mesh.computeVertexNormals();
}
var ShapeGeometry = class extends BufferGeometry {
  constructor(shape, segments = 12) {
    super();
    build(this, shape, 0, segments);
  }
};
var ExtrudeGeometry = class extends BufferGeometry {
  constructor(shape, { depth = 1, curveSegments = 12 } = {}) {
    super();
    if (!Number.isFinite(depth) || depth < 0) throw RangeError("Invalid extrusion depth");
    build(this, shape, depth, curveSegments);
  }
};

// web/wlxk-bloom.js
var screenVertex = `#version 300 es
out vec2 uv;
void main(){
  uv = vec2((gl_VertexID << 1) & 2, gl_VertexID & 2);
  gl_Position = vec4(uv*2.-1.,0.,1.);
}`;
var filterFragment = `#version 300 es
precision highp float;
uniform sampler2D source, glow;
uniform vec2 axis;
uniform float threshold, strength;
uniform int stage;
in vec2 uv;
out vec4 outputPixel;
void main(){
  vec4 c=texture(source,uv);
  if(stage==0){
    float peak=max(max(c.r,c.g),c.b);
    float light=smoothstep(threshold-.035,threshold+.035,peak);
    outputPixel=vec4(c.rgb*light,1.);
  }else if(stage==1){
    vec3 blurred=c.rgb*.24;
    for(int i=1;i<=4;i++){
      vec2 stepUv=float(i)*axis;
      float weight=i==1?.19:i==2?.12:i==3?.05:.02;
      blurred+=weight*(texture(source,uv+stepUv).rgb+texture(source,uv-stepUv).rgb);
    }
    outputPixel=vec4(blurred,1.);
  }else{
    vec3 halo=texture(glow,uv).rgb;
    outputPixel=vec4(c.rgb+strength*halo*(1.-c.rgb),c.a);
  }
}`;
var RenderPass = class {
  enabled = true;
  constructor(scene, camera) {
    Object.assign(this, { scene, camera });
  }
  render(renderer) {
    renderer.render(this.scene, this.camera);
  }
};
var EffectComposer = class {
  constructor(renderer) {
    this.renderer = renderer;
    this.passes = [];
  }
  addPass(pass) {
    this.passes.push(pass);
  }
  setSize(w, h) {
    for (const p of this.passes) p.setSize?.(w, h);
  }
  render() {
    for (const pass of this.passes) if (pass.enabled !== false) pass.render(this.renderer);
  }
  dispose() {
    for (const pass of this.passes) pass.dispose?.();
    this.passes.length = 0;
  }
};
var UnrealBloomPass = class {
  enabled = true;
  constructor(resolution, strength = 1, radius = 0, threshold = 0) {
    Object.assign(this, { resolution: resolution.clone(), strength, radius, threshold });
  }
  setSize(width, height) {
    this.resolution.set(width, height);
  }
  dispose() {
    this.release?.();
  }
  allocate(renderer, width, height) {
    this.dispose();
    const gl = renderer.getContext(), textures = [], targets = [];
    const program = gl.createProgram(), vao = gl.createVertexArray();
    this.release = renderer.track(null, () => {
      gl.deleteProgram(program);
      gl.deleteVertexArray(vao);
      for (const target of targets) gl.deleteFramebuffer(target);
      for (const tex of textures) gl.deleteTexture(tex);
      this.buffers = this.release = null;
    });
    try {
      for (const [type, source] of [
        [gl.VERTEX_SHADER, screenVertex],
        [gl.FRAGMENT_SHADER, filterFragment]
      ]) {
        const stage = gl.createShader(type);
        gl.shaderSource(stage, source);
        gl.compileShader(stage);
        gl.attachShader(program, stage);
        gl.deleteShader(stage);
        if (!gl.getShaderParameter(stage, gl.COMPILE_STATUS)) throw Error(gl.getShaderInfoLog(stage));
      }
      gl.linkProgram(program);
      if (!gl.getProgramParameter(program, gl.LINK_STATUS)) throw Error(gl.getProgramInfoLog(program));
      const w = Math.ceil(width / 2), h = Math.ceil(height / 2);
      for (let slot = 0; slot < 3; slot++) {
        const texture = gl.createTexture();
        textures.push(texture);
        gl.bindTexture(gl.TEXTURE_2D, texture);
        gl.texStorage2D(gl.TEXTURE_2D, 1, gl.RGBA8, slot ? w : width, slot ? h : height);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);
        gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);
        if (!slot) continue;
        const target = gl.createFramebuffer();
        targets.push(target);
        gl.bindFramebuffer(gl.FRAMEBUFFER, target);
        gl.framebufferTexture2D(gl.FRAMEBUFFER, gl.COLOR_ATTACHMENT0, gl.TEXTURE_2D, texture, 0);
        if (gl.checkFramebufferStatus(gl.FRAMEBUFFER) !== gl.FRAMEBUFFER_COMPLETE)
          throw Error("Incomplete bloom target");
      }
      const u = {};
      for (const key of ["source", "glow", "stage", "threshold", "axis", "strength"])
        u[key] = gl.getUniformLocation(program, key);
      this.buffers = { gl, width, height, w, h, program, vao, textures, targets, u };
    } catch (error) {
      this.dispose();
      throw error;
    } finally {
      gl.bindFramebuffer(gl.FRAMEBUFFER, null);
    }
  }
  render(renderer) {
    const gl = renderer.getContext();
    const { drawingBufferWidth: width, drawingBufferHeight: height } = gl;
    if (gl.isContextLost() || !width || !height || this.strength <= 0) return;
    gl.activeTexture(gl.TEXTURE0);
    if (this.buffers?.gl !== gl || this.buffers.width !== width || this.buffers.height !== height)
      this.allocate(renderer, width, height);
    const {
      program,
      vao,
      u,
      w,
      h,
      textures: [scene, a, b],
      targets: [first, second]
    } = this.buffers;
    gl.bindTexture(gl.TEXTURE_2D, scene);
    gl.copyTexSubImage2D(gl.TEXTURE_2D, 0, 0, 0, 0, 0, width, height);
    gl.bindVertexArray(vao);
    gl.useProgram(program);
    gl.disable(gl.DEPTH_TEST);
    gl.disable(gl.BLEND);
    gl.disable(gl.CULL_FACE);
    gl.colorMask(true, true, true, true);
    gl.uniform1f(u.threshold, this.threshold);
    gl.uniform1f(u.strength, this.strength);
    gl.uniform1i(u.source, 0);
    gl.uniform1i(u.glow, 1);
    gl.activeTexture(gl.TEXTURE1);
    gl.bindTexture(gl.TEXTURE_2D, scene);
    gl.activeTexture(gl.TEXTURE0);
    const draw = (stage, target, source, x = 0, y = 0) => {
      gl.bindFramebuffer(gl.FRAMEBUFFER, target);
      gl.bindTexture(gl.TEXTURE_2D, source);
      gl.uniform1i(u.stage, stage);
      gl.uniform2f(u.axis, x, y);
      gl.drawArrays(gl.TRIANGLES, 0, 3);
    };
    gl.viewport(0, 0, w, h);
    const span = 0.65 + Math.max(0, this.radius) * 1.6;
    draw(0, first, scene);
    draw(1, second, a, span / w, 0);
    draw(1, first, b, 0, span / h);
    gl.activeTexture(gl.TEXTURE1);
    gl.bindTexture(gl.TEXTURE_2D, a);
    gl.activeTexture(gl.TEXTURE0);
    gl.viewport(0, 0, width, height);
    draw(2, null, scene);
    gl.bindVertexArray(null);
  }
};

// web/wlxk.js
var Clock = class {
  constructor(autoStart = true) {
    this.autoStart = autoStart;
    this.running = false;
    this.elapsedTime = 0;
  }
  start() {
    this.running = true;
    this.elapsedTime = 0;
    this.previous = performance.now();
  }
  stop() {
    if (this.running) this.getDelta();
    this.running = this.autoStart = false;
  }
  getDelta() {
    if (!this.running) {
      if (this.autoStart) this.start();
      return 0;
    }
    const time = performance.now();
    const delta = (time - this.previous) * 1e-3;
    this.previous = time;
    this.elapsedTime += delta;
    return delta;
  }
  getElapsedTime() {
    this.getDelta();
    return this.elapsedTime;
  }
};
var PointsMaterial = class extends ShaderMaterial {
  constructor(options = {}) {
    super({ size: 1, sizeAttenuation: true, vertexColors: false, ...options });
    const live = (read) => ({
      get value() {
        return read();
      }
    });
    this.uniforms = {
      pointSize: live(() => this.size),
      attenuate: live(() => this.sizeAttenuation),
      useVertexTint: live(() => this.vertexColors),
      pointTint: live(() => this.color),
      alpha: live(() => this.opacity),
      pointTexture: live(() => this.map || 0),
      textured: live(() => !!this.map?.image?.width)
    };
    this.vertexShader = `
      uniform float screenHeight, pointSize;
      uniform bool attenuate, useVertexTint;
      uniform vec3 pointTint;
      varying vec3 tint;
      void main(){
        vec4 eye = modelViewMatrix * vec4(position,1.);
        gl_Position = projectionMatrix * eye;
        gl_PointSize = pointSize * (attenuate ? screenHeight * .5/max(-eye.z,.0001) : 1.);
        tint = pointTint * (useVertexTint ? color : vec3(1.));
      }`;
    this.fragmentShader = `
      uniform float alpha;
      uniform sampler2D pointTexture;
      uniform bool textured;
      varying vec3 tint;
      void main(){
        vec2 tc = vec2(gl_PointCoord.x,1.-gl_PointCoord.y);
        vec4 texel = textured ? texture(pointTexture,tc) : vec4(1.);
        gl_FragColor = vec4(texel.rgb * pow(max(tint,vec3(0.)),vec3(1./2.2)),alpha*texel.a);
      }`;
  }
};
var Points = class extends Mesh {
  mode = "POINTS";
  isPoints = true;
  isMesh = false;
};

// web/index.js
var version = "moonrend.scene.v1";
export {
  ACESFilmicToneMapping,
  AdditiveBlending,
  AmbientLight,
  AxesHelper,
  BackSide,
  Box3,
  Box3Helper,
  BoxGeometry,
  BufferAttribute,
  BufferGeometry,
  CanvasTexture,
  CapsuleGeometry,
  CatmullRomCurve3,
  CircleGeometry,
  Clock,
  Color,
  ConeGeometry,
  ConvexGeometry,
  CurvePath,
  CylinderGeometry,
  DirectionalLight,
  Disposable,
  DoubleSide,
  DynamicDrawUsage,
  EffectComposer,
  Euler,
  ExtrudeGeometry,
  Float32BufferAttribute,
  Fog,
  FogExp2,
  FrontSide,
  GridHelper,
  Group,
  HemisphereLight,
  IcosahedronGeometry,
  InstancedMesh,
  Line,
  LineBasicMaterial,
  LineCurve3,
  LineLoop,
  LineSegments,
  MOUSE,
  MathUtils,
  Matrix4,
  Mesh,
  MeshBasicMaterial,
  MeshStandardMaterial,
  NeutralToneMapping,
  OBJLoader,
  Object3D,
  OrbitControls,
  OrthographicCamera,
  PCFSoftShadowMap,
  Path,
  PerspectiveCamera,
  Plane,
  PlaneGeometry,
  PointLight,
  Points,
  PointsMaterial,
  Quaternion,
  Raycaster,
  Reflector,
  RenderPass,
  RepeatWrapping,
  RingGeometry,
  RoundedBoxGeometry,
  SRGBColorSpace,
  STLLoader,
  Scene,
  ShaderMaterial,
  ShadowMaterial,
  Shape,
  ShapeGeometry,
  Sphere,
  SphereGeometry,
  Spherical,
  SpotLight,
  Sprite,
  SpriteMaterial,
  TOUCH,
  TextureLoader,
  TorusGeometry,
  TransformControls,
  TubeGeometry,
  Uint32BufferAttribute,
  UnrealBloomPass,
  Vector2,
  Vector3,
  WebGLRenderer,
  clamp,
  version
};
