import AvisoActualizacion from '@/components/AvisoActualizacion'
import SesionYAvisos from '@/components/SesionYAvisos'
import { Slot } from 'expo-router'
import { StatusBar } from 'expo-status-bar'
import { View } from 'react-native'

const RootLayout = () => {
    return (
        <View style={{ flex: 1 }}>
            <Slot />
            <SesionYAvisos />
            <AvisoActualizacion />
            <StatusBar style='light' />
        </View>
    )
}

export default RootLayout
