import app from './app.js'
import { env } from './config/env.js'
import { indicadoresService } from './service/index.js'

app.listen(env.PORTA, () => {
  console.log(`🚀 Servidor rodando na porta ${env.PORTA}`)
  // Calcula os indicadores antes da primeira visita
  indicadoresService.aquecer()
})
