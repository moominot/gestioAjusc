/** Advertència sobre la qualitat de les dades històriques (comparativa i estadístiques). */
export function AvisDades() {
  return (
    <div role="note" className="max-w-3xl rounded-lg border border-amber-300 bg-amber-50 p-4 text-sm text-amber-900">
      <p className="font-semibold">⚠ Preneu aquestes dades amb cautela</p>
      <p className="mt-1">
        No es disposa de totes les dades històriques i el nivell de detall és desigual entre campionats i
        temporades. La informació que es mostra aquí pot contenir errors.
      </p>
    </div>
  )
}
