import { Palette } from '@/constants/palette'
import { Ionicons } from '@expo/vector-icons'
import * as Updates from 'expo-updates'
import { useEffect, useRef, useState } from 'react'
import { AppState, Pressable, StyleSheet, Text, View } from 'react-native'
import { useSafeAreaInsets } from 'react-native-safe-area-context'

// Actualizaciones por internet (EAS Update). Al abrir la app y al volver a ella, busca si hay una versión nueva;
// si la hay, la descarga y ofrece reiniciar. Sin señal no hace nada (la app sigue igual).
// En desarrollo (Expo Go / npm start) está apagado.
const ACTIVO = !__DEV__ && Updates.isEnabled
const CADA_MS = 10 * 60 * 1000 // no revisar más de una vez cada 10 minutos

const AvisoActualizacion = () => {
  const insets = useSafeAreaInsets()
  const [lista, setLista] = useState(false)
  const ultima = useRef(0)
  const buscando = useRef(false)

  useEffect(() => {
    if (!ACTIVO) return
    const revisar = async () => {
      if (buscando.current || Date.now() - ultima.current < CADA_MS) return
      buscando.current = true
      ultima.current = Date.now()
      try {
        const r = await Updates.checkForUpdateAsync()
        if (r.isAvailable) {
          const f = await Updates.fetchUpdateAsync()
          if (f.isNew) setLista(true)
        }
      } catch { /* sin conexión o servidor no disponible: se intenta la próxima vez */ }
      buscando.current = false
    }
    revisar()
    const sub = AppState.addEventListener('change', (e) => { if (e === 'active') revisar() })
    return () => sub.remove()
  }, [])

  if (!lista) return null
  return (
    <View style={[styles.caja, { bottom: insets.bottom + 16 }]}>
      <Ionicons name="cloud-download-outline" size={22} color={Palette.onNavy} />
      <View style={{ flex: 1 }}>
        <Text style={styles.titulo}>Hay una actualización</Text>
        <Text style={styles.texto}>Reinicia la app para usar la versión nueva.</Text>
      </View>
      <Pressable onPress={() => setLista(false)} style={styles.btnSec} hitSlop={6}>
        <Text style={styles.btnSecText}>Después</Text>
      </Pressable>
      <Pressable onPress={() => { Updates.reloadAsync().catch(() => setLista(false)) }} style={styles.btn} hitSlop={6}>
        <Text style={styles.btnText}>Reiniciar ahora</Text>
      </Pressable>
    </View>
  )
}

export default AvisoActualizacion

const styles = StyleSheet.create({
  caja: {
    position: 'absolute', left: 12, right: 12, flexDirection: 'row', alignItems: 'center', gap: 10,
    backgroundColor: Palette.navy, borderRadius: 14, paddingVertical: 12, paddingHorizontal: 14,
    shadowColor: Palette.shadow, shadowOpacity: 0.25, shadowRadius: 8, shadowOffset: { width: 0, height: 3 }, elevation: 8,
  },
  titulo: { color: Palette.onNavy, fontWeight: '700', fontSize: 15 },
  texto: { color: Palette.onNavyMuted, fontSize: 12, marginTop: 2 },
  btnSec: { paddingVertical: 8, paddingHorizontal: 8 },
  btnSecText: { color: Palette.onNavyMuted, fontWeight: '600', fontSize: 13 },
  btn: { backgroundColor: Palette.orange, borderRadius: 10, paddingVertical: 8, paddingHorizontal: 12 },
  btnText: { color: Palette.white, fontWeight: '700', fontSize: 13 },
})
