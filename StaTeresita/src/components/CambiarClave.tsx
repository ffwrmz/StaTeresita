import { Palette } from '@/constants/palette'
import { cambiarClaveDe, cambiarMiClave, CLAVE_MINIMA, validarClaveNueva } from '@/lib/clave'
import { Ionicons } from '@expo/vector-icons'
import { useEffect, useState } from 'react'
import { ActivityIndicator, Alert, KeyboardAvoidingView, Modal, Platform, Pressable, StyleSheet, Text, TextInput, View } from 'react-native'

// Ventana para cambiar contraseña.
//  - Sin "trabajador": cambia la mía (pide la actual).
//  - Con "trabajador": el gerente le pone una nueva (no pide la actual).
interface Props {
  visible: boolean
  onClose: () => void
  trabajador?: { id: string; nombre: string }
}

const Campo = ({ label, value, onChange, ver }: { label: string; value: string; onChange: (t: string) => void; ver: boolean }) => (
  <View style={{ gap: 4 }}>
    <Text style={styles.label}>{label}</Text>
    <TextInput style={styles.input} value={value} onChangeText={onChange} secureTextEntry={!ver}
      autoCapitalize="none" autoCorrect={false} textContentType="password" placeholderTextColor={Palette.textFaint} />
  </View>
)

const CambiarClave = ({ visible, onClose, trabajador }: Props) => {
  const [actual, setActual] = useState('')
  const [nueva, setNueva] = useState('')
  const [repetir, setRepetir] = useState('')
  const [ver, setVer] = useState(false)
  const [guardando, setGuardando] = useState(false)
  const [error, setError] = useState<string | null>(null)

  useEffect(() => { if (visible) { setActual(''); setNueva(''); setRepetir(''); setVer(false); setError(null) } }, [visible])

  const guardar = async () => {
    if (!trabajador && !actual) { setError('Escribe tu contraseña actual.'); return }
    const v = validarClaveNueva(nueva, repetir)
    if (v) { setError(v); return }
    setError(null)
    setGuardando(true)
    try {
      if (trabajador) await cambiarClaveDe(trabajador.id, nueva)
      else await cambiarMiClave(actual, nueva)
      onClose()
      Alert.alert('Contraseña cambiada', trabajador
        ? `${trabajador.nombre} ya puede entrar con la contraseña nueva. Entrégasela en persona.`
        : 'Desde ahora entras con tu contraseña nueva.')
    } catch (e: any) {
      setError(e?.message ?? String(e))
    } finally {
      setGuardando(false)
    }
  }

  return (
    <Modal visible={visible} transparent animationType="fade" onRequestClose={onClose}>
      <KeyboardAvoidingView behavior={Platform.OS === 'ios' ? 'padding' : undefined} style={styles.fondo}>
        <View style={styles.caja}>
          <View style={styles.cabecera}>
            <Ionicons name="key-outline" size={22} color={Palette.navy} />
            <Text style={styles.titulo}>{trabajador ? `Contraseña de ${trabajador.nombre}` : 'Cambiar mi contraseña'}</Text>
          </View>
          <Text style={styles.sub}>
            {trabajador ? 'Pon una contraseña nueva; la anterior deja de servir.' : `La nueva debe tener al menos ${CLAVE_MINIMA} caracteres.`}
          </Text>

          {!trabajador && <Campo label="Contraseña actual" value={actual} onChange={setActual} ver={ver} />}
          <Campo label="Contraseña nueva" value={nueva} onChange={setNueva} ver={ver} />
          <Campo label="Repetir contraseña nueva" value={repetir} onChange={setRepetir} ver={ver} />

          <Pressable style={styles.ver} onPress={() => setVer((x) => !x)} hitSlop={6}>
            <Ionicons name={ver ? 'eye-off-outline' : 'eye-outline'} size={18} color={Palette.navy} />
            <Text style={styles.verText}>{ver ? 'Ocultar' : 'Mostrar'} contraseñas</Text>
          </Pressable>

          {!!error && <Text style={styles.error}>{error}</Text>}

          <View style={styles.botones}>
            <Pressable style={styles.botonSec} onPress={onClose} disabled={guardando}>
              <Text style={styles.botonSecText}>Cancelar</Text>
            </Pressable>
            <Pressable style={[styles.boton, guardando && { opacity: 0.6 }]} onPress={guardar} disabled={guardando}>
              {guardando ? <ActivityIndicator color={Palette.white} /> : <Text style={styles.botonText}>Guardar</Text>}
            </Pressable>
          </View>
        </View>
      </KeyboardAvoidingView>
    </Modal>
  )
}

export default CambiarClave

const styles = StyleSheet.create({
  fondo: { flex: 1, backgroundColor: Palette.overlay, justifyContent: 'center', padding: 20 },
  caja: { backgroundColor: Palette.card, borderRadius: 18, padding: 18, gap: 12 },
  cabecera: { flexDirection: 'row', alignItems: 'center', gap: 8 },
  titulo: { flex: 1, fontSize: 18, fontWeight: '800', color: Palette.text },
  sub: { fontSize: 13, color: Palette.textMuted },
  label: { fontSize: 13, fontWeight: '700', color: Palette.text },
  input: { backgroundColor: Palette.inputFill, borderRadius: 12, paddingHorizontal: 14, height: 48, fontSize: 16, color: Palette.text },
  ver: { flexDirection: 'row', alignItems: 'center', gap: 6, alignSelf: 'flex-start' },
  verText: { fontSize: 13, fontWeight: '700', color: Palette.navy },
  error: { fontSize: 13, fontWeight: '700', color: Palette.orangeDark, backgroundColor: Palette.orangeSoft, borderRadius: 10, padding: 10 },
  botones: { flexDirection: 'row', gap: 10, marginTop: 4 },
  boton: { flex: 1, backgroundColor: Palette.orange, borderRadius: 12, height: 48, alignItems: 'center', justifyContent: 'center' },
  botonText: { color: Palette.white, fontSize: 15, fontWeight: '800' },
  botonSec: { flex: 1, backgroundColor: Palette.navySoft, borderRadius: 12, height: 48, alignItems: 'center', justifyContent: 'center' },
  botonSecText: { color: Palette.navy, fontSize: 15, fontWeight: '800' },
})
