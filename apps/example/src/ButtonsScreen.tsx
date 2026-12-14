import { useState } from 'react'
import { Button, View, type ButtonControlSize, type ButtonStyle } from 'nitro-ui-renderer'
import { Text } from './Text'

const styles: ButtonStyle[] = ['plain', 'gray', 'tinted', 'filled', 'bordered', 'glass', 'prominentGlass']
const sizes: ButtonControlSize[] = ['mini', 'small', 'regular', 'large']

export function ButtonsScreen() {
  const [presses, setPresses] = useState(0)
  const [disabled, setDisabled] = useState(false)
  const press = () => setPresses((count) => count + 1)

  return (
    <View layout={{ flex: 1, justifyContent: 'center', padding: 24 }}>
      <Text fontSize={17}>{`Presses: ${presses}`}</Text>
      {styles.map((buttonStyle) => (
        <Button
          key={buttonStyle}
          title={buttonStyle}
          buttonStyle={buttonStyle}
          disabled={disabled}
          layout={{ marginTop: 12 }}
          onPress={press}
        />
      ))}
      <View layout={{ flexDirection: 'row', alignItems: 'center', marginTop: 12 }}>
        {sizes.map((controlSize) => (
          <Button
            key={controlSize}
            title={controlSize}
            buttonStyle="gray"
            controlSize={controlSize}
            disabled={disabled}
            layout={{ marginRight: 12 }}
            onPress={press}
          />
        ))}
      </View>
      <Button
        title={disabled ? 'Enable the buttons' : 'Disable the buttons'}
        buttonStyle="bordered"
        layout={{ marginTop: 20 }}
        onPress={() => setDisabled((value) => !value)}
      />
    </View>
  )
}
