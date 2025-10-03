# Simulador de Examen Práctico de Kubernetes (CKA/CKAD)

Bienvenido al Simulador de Examen Práctico de Kubernetes. Esta herramienta está diseñada para ayudarte a prepararte para los exámenes de certificación CKA (Certified Kubernetes Administrator) y CKAD (Certified Kubernetes Application Developer) de la Cloud Native Computing Foundation (CNCF).

## 🚀 Características Principales

- **Simulación de entorno real**: Practica con un clúster de Kubernetes real (usando Minikube)
- **6 tareas prácticas**: Basadas en los dominios de los exámenes oficiales
- **Sistema de puntuación automático**: Obtén retroalimentación inmediata sobre tu desempeño
- **Interfaz web intuitiva**: Fácil de usar y navegar
- **Temporizador**: Controla tu tiempo como en el examen real
- **Resultados detallados**: Revisa tu puntuación y áreas de mejora

## 📋 Requisitos del Sistema

- Sistema operativo: Linux, macOS o Windows con WSL2
- Docker instalado
- Minikube (se instalará automáticamente si no está presente)
- kubectl (se instalará automáticamente si no está presente)
- Python 3.6 o superior
- Navegador web moderno (Chrome, Firefox, Edge, Safari)

## 🛠️ Instalación

1. Clona el repositorio o descarga los archivos:
   ```bash
   git clone https://github.com/tu-usuario/kubernetes-exam-simulator.git
   cd kubernetes-exam-simulator
   ```

2. Haz que los scripts sean ejecutables:
   ```bash
   chmod +x start.sh run-exam.sh exam-simulator.sh
   ```

3. Inicia el servidor:
   ```bash
   ./start.sh
   ```

4. Abre tu navegador en:
   ```
   http://localhost:8000
   ```

## 🎯 Estructura del Examen

El examen simulado consta de 6 tareas que cubren los siguientes temas:

1. **Configuración y Despliegue** (3 puntos)
   - Crear un Deployment con múltiples réplicas

2. **Networking** (4 puntos)
   - Exponer aplicaciones usando Services

3. **Escalado y Troubleshooting** (4 puntos)
   - Escalar aplicaciones y revisar logs

4. **Persistencia de Datos** (4 puntos)
   - Crear y usar PersistentVolumeClaims (PVC)

5. **Gestión de Recursos** (5 puntos)
   - Configurar ResourceQuotas y límites

6. **Limpieza** (5 puntos)
   - Eliminar recursos y namespaces

**Puntuación máxima posible: 25 puntos**

## 📊 Sistema de Puntuación

- **90-100%**: 🎉 ¡Excelente trabajo! Has aprobado con honores.
- **70-89%**: 👍 ¡Buen trabajo! Has aprobado el examen.
- **50-69%**: 🤔 Aprobado, pero hay margen de mejora.
- **0-49%**: 📚 Necesitas más práctica. Te recomendamos repasar los conceptos fundamentales.

## 📂 Archivos del Proyecto

- `start.sh`: Inicia el servidor web y verifica dependencias
- `exam-simulator.sh`: Contiene la lógica del examen práctico
- `run-exam.sh`: Script auxiliar para ejecutar el examen
- `server.py`: Servidor web local
- `index.html`: Interfaz de usuario del simulador
- `pvc-data-claim.yaml`: Ejemplo de manifiesto para PVC
- `resource-quota.yaml`: Ejemplo de manifiesto para ResourceQuota

## 🧪 Ejecutando el Examen

1. Completa todas las tarjetas de estudio en la interfaz web
2. Haz clic en "Iniciar Examen Práctico"
3. Sigue las instrucciones en la terminal que se abrirá
4. Ejecuta los comandos necesarios para completar cada tarea
5. Al finalizar, recibirás un resumen detallado de tu rendimiento

## 📝 Archivos de Resultados

Al completar el examen, se generará automáticamente un archivo con el siguiente formato:
```
resultado_examen_AAAA-MM-DD_HH-MM-SS.txt
```

Este archivo contiene:
- Fecha y hora del examen
- Puntuación total y porcentaje
- Desglose de puntuación por tarea

## 🤝 Contribuciones

¡Las contribuciones son bienvenidas! Si encuentras algún error o tienes sugerencias para mejorar el simulador, por favor abre un issue o envía un pull request.

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Consulta el archivo [LICENSE](LICENSE) para más información.

## 🙏 Agradecimientos

- A la comunidad de Kubernetes por su increíble documentación
- A todos los contribuyentes que han ayudado a mejorar este simulador

---

¡Feliz aprendizaje y mucha suerte en tu certificación de Kubernetes! 🚀
