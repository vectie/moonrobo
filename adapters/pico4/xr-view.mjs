export async function createXrView(session) {
  const gl = document.createElement('canvas').getContext('webgl', { alpha: false })
  if (!gl) throw new Error('WebGL could not start')
  try {
    await gl.makeXRCompatible()
    const layer = new XRWebGLLayer(session, gl)
    session.updateRenderState({ baseLayer: layer })

    const compile = (kind, source) => {
      const shader = gl.createShader(kind)
      gl.shaderSource(shader, source)
      gl.compileShader(shader)
      if (!gl.getShaderParameter(shader, gl.COMPILE_STATUS)) {
        throw new Error(gl.getShaderInfoLog(shader))
      }
      return shader
    }
    const program = gl.createProgram()
    gl.attachShader(program, compile(gl.VERTEX_SHADER, `
      attribute vec2 point;
      uniform mat4 projection, eye, head;
      varying vec2 uv;
      void main() {
        uv = vec2(.5 + point.x, .5 - point.y);
        gl_Position = projection * eye * head * vec4(point.x * 1.44, point.y * 1.12, -1.8, 1.);
      }`))
    gl.attachShader(program, compile(gl.FRAGMENT_SHADER, `
      precision mediump float;
      uniform sampler2D camera;
      varying vec2 uv;
      void main() { gl_FragColor = texture2D(camera, uv); }`))
    gl.linkProgram(program)
    if (!gl.getProgramParameter(program, gl.LINK_STATUS)) {
      throw new Error(gl.getProgramInfoLog(program))
    }
    gl.useProgram(program)
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer())
    gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-.5, -.5, .5, -.5, -.5, .5, .5, .5]), gl.STATIC_DRAW)
    const point = gl.getAttribLocation(program, 'point')
    gl.enableVertexAttribArray(point)
    gl.vertexAttribPointer(point, 2, gl.FLOAT, false, 0, 0)
    const projection = gl.getUniformLocation(program, 'projection')
    const eye = gl.getUniformLocation(program, 'eye')
    const head = gl.getUniformLocation(program, 'head')
    gl.bindTexture(gl.TEXTURE_2D, gl.createTexture())
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE)
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE)
    gl.clearColor(.025, .035, .045, 1)
    let previous = -1
    return {
      dispose() { gl.getExtension('WEBGL_lose_context')?.loseContext() },
      draw(pose, canvas, revision) {
        if (gl.isContextLost()) throw new Error('VR display disconnected')
        gl.bindFramebuffer(gl.FRAMEBUFFER, layer.framebuffer)
        gl.clear(gl.COLOR_BUFFER_BIT)
        if (!pose) return
        if (revision !== previous) {
          gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, canvas)
          previous = revision
        }
        gl.uniformMatrix4fv(head, false, pose.transform.matrix)
        for (const view of pose.views) {
          const viewport = layer.getViewport(view)
          gl.viewport(viewport.x, viewport.y, viewport.width, viewport.height)
          gl.uniformMatrix4fv(projection, false, view.projectionMatrix)
          gl.uniformMatrix4fv(eye, false, view.transform.inverse.matrix)
          gl.drawArrays(gl.TRIANGLE_STRIP, 0, 4)
        }
      }
    }
  } catch (error) {
    gl.getExtension('WEBGL_lose_context')?.loseContext()
    throw error
  }
}
