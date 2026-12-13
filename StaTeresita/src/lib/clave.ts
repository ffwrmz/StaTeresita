import { supabase } from '@/lib/supabase'

// Cambio de contraseña.
//  - cambiarMiClave: cualquier usuario. Comprueba la contraseña actual entrando de nuevo con su RUT
//    (función login-rut) y luego guarda la nueva con supabase.auth.updateUser.
//  - cambiarClaveDe: el gerente le pone una contraseña nueva a un trabajador sin saber la anterior
//    (función gestionar-trabajador, acción "cambiar_password"; la clave de servicio queda en Supabase).

export const CLAVE_MINIMA = 6

// Mensaje en español que devuelve una Edge Function (viene en el cuerpo de la respuesta)
const mensajeDe = async (error: any, porDefecto: string) => {
  if (error?.name === 'FunctionsFetchError') return 'No hay conexión. Revisa tu internet e inténtalo de nuevo.'
  try { const j = await error?.context?.json?.(); if (j?.error) return String(j.error) } catch {}
  return porDefecto
}

export const validarClaveNueva = (nueva: string, repetir: string) => {
  if (nueva.length < CLAVE_MINIMA) return `La contraseña nueva debe tener al menos ${CLAVE_MINIMA} caracteres.`
  if (nueva !== repetir) return 'Las contraseñas nuevas no coinciden.'
  return null
}

export const cambiarMiClave = async (actual: string, nueva: string) => {
  const { data: { user } } = await supabase.auth.getUser()
  if (!user) throw new Error('Tu sesión expiró. Vuelve a iniciar sesión.')
  const { data: perfil } = await supabase.from('perfiles').select('rut').eq('id', user.id).single()
  if (!perfil?.rut) throw new Error('Tu cuenta no tiene RUT registrado. Pídele al gerente que lo agregue.')
  if (actual === nueva) throw new Error('La contraseña nueva debe ser distinta de la actual.')

  // 1) Comprobar la contraseña actual (igual que al iniciar sesión)
  const { data, error } = await supabase.functions.invoke('login-rut', { body: { rut: perfil.rut, password: actual } })
  if (error) {
    const m = await mensajeDe(error, 'La contraseña actual no es correcta.')
    throw new Error(m === 'RUT o contraseña incorrectos' ? 'La contraseña actual no es correcta.' : m)
  }
  // 2) Sesión recién verificada (Supabase puede exigirla para cambiar la contraseña) y guardar la nueva
  const s = await supabase.auth.setSession({ access_token: (data as any).access_token, refresh_token: (data as any).refresh_token })
  if (s.error) throw new Error('No se pudo comprobar tu sesión. Inténtalo de nuevo.')
  const { error: e2 } = await supabase.auth.updateUser({ password: nueva })
  if (e2) throw new Error(/different from the old/i.test(e2.message) ? 'La contraseña nueva debe ser distinta de la actual.'
    : /weak|at least/i.test(e2.message) ? 'La contraseña nueva es muy débil. Usa una más larga.'
    : 'No se pudo cambiar la contraseña: ' + e2.message)
}

export const cambiarClaveDe = async (trabajadorId: string, nueva: string) => {
  const { data, error } = await supabase.functions.invoke('gestionar-trabajador', { body: { accion: 'cambiar_password', id: trabajadorId, password: nueva } })
  if (error) {
    const m = await mensajeDe(error, 'No se pudo cambiar la contraseña.')
    throw new Error(m === 'Acción no válida.' ? 'Falta actualizar la función gestionar-trabajador en Supabase (ver docs/runbook.md).' : m)
  }
  if ((data as any)?.error) throw new Error((data as any).error)
}
