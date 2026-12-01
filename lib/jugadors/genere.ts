import { clientAnonim } from '../supabase/anonim'

/** Categories de la més alta (1) a la més baixa (5), en masculí i en femení. */
export const CATEGORIES_M = ['Gran Gran Mestre', 'Gran Mestre', 'Mestre', 'Expert', 'Avançat']
export const CATEGORIES_F = ['Gran Gran Mestra', 'Gran Mestra', 'Mestra', 'Experta', 'Avançada']

/** Nom de la categoria `n` (1 a 5) pel gènere indicat. */
export const nomCategoria = (n: number, femeni: boolean) => (femeni ? CATEGORIES_F : CATEGORIES_M)[n - 1]

/** Passa a femení un nom de categoria en masculí (el que publica la base de dades). */
export const categoriaFemenina = (nom: string | null | undefined) => {
  const i = nom ? CATEGORIES_M.indexOf(nom) : -1
  return i < 0 ? (nom ?? null) : CATEGORIES_F[i]
}

/** Números de les jugadores, per escriure'n la categoria en femení. */
export async function jugadoresFemenines(): Promise<Set<number>> {
  const { data } = await clientAnonim().rpc('jugadores_femenines')
  return new Set((data as number[] | null) ?? [])
}
