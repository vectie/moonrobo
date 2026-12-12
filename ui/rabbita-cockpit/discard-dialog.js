// The packaged web view has no JavaScript confirm panel. Use the same modal
// as the browser, including when a Design or Trials dialog is already open.
export function askToDiscard(doc, question) {
  const dialog = doc.createElement('dialog')
  dialog.dataset.discardDialog = ''
  dialog.setAttribute('aria-labelledby', 'discard-question')
  dialog.innerHTML = `<p id="discard-question"></p><div>
    <button type="button" data-keep autofocus>Keep draft</button>
    <button type="button" data-discard>Discard draft</button>
  </div>`
  dialog.querySelector('p').textContent = question
  dialog.querySelector('[data-keep]').onclick = () => dialog.close()
  dialog.querySelector('[data-discard]').onclick = () => dialog.close('discard')
  doc.body.append(dialog)
  dialog.showModal()
  return new Promise(resolve => {
    dialog.onclose = () => {
      dialog.remove()
      resolve(dialog.returnValue === 'discard')
    }
  })
}
