# Sistema de Monitoreo de Emisiones CO2 - Parque Automotor

Si no sabes crear un Pull Request usa: [Crear una Issue para solicitudes de contenido]([https://github.com/tu-usuario/tu-repositorio/issues/new](https://github.com/AndresAnchicoB/proyecto-gestion-informacion-co2/issues/new))  
Para reportar errores de sintaxis o ejecución SQL usa: [Crear una Issue para errores (bugs)](https://github.com/tu-usuario/tu-repositorio/issues/new)

---

## 🎯 Objetivo
Repositorio oficial del equipo para el desarrollo de la base de datos y la prueba técnica de **Gestión de la Información**, enfocada en el monitoreo de emisiones de $CO_2$ del parque automotor utilizando **Oracle Database**.

---

## 🛠️ Herramientas y Requisitos
Para trabajar en este proyecto de manera sincronizada, asegúrate de contar con las siguientes herramientas:
* **Base de Datos:** [Oracle Database 19c o superior](https://www.oracle.com/database/technologies/oracle-database-software-downloads.html)
* **Entorno de Desarrollo (IDE):** [Oracle SQL Developer](https://www.oracle.com/database/sqldeveloper/technologies/download/) o [SQLcl](https://www.oracle.com/database/technologies/appdev/sqlcl.html) para ejecutar y probar los scripts.
* **Control de Versiones:** Git y [GitHub Desktop](https://desktop.github.com/) (opcional, si prefieres interfaz gráfica).

---

## 📂 Estructura del Repositorio
* `01_modelo_fisico.sql`: Creación de tablas, secuencias, restricciones e índices estratégicos.
* `02_datos.sql`: Poblado de datos iniciales, operaciones `MERGE` e `INSERT ALL`.
* `03_consultas.sql`: Consultas básicas y analíticas complejas (con uso de `RANK()`, `LAG()`, CTEs).
* `diagrama_er.png`: Diagrama Entidad-Relación conceptual.
* `informe.pdf`: Documento con respuestas teóricas, diseño lógico y planes de ejecución.

---

## 📥 Obtener el código fuente y proponer cambios

1. **Clonar el repositorio** en tu máquina local:
   ```bash
   git clone https://github.com/tu-usuario/tu-repositorio.git
   ```
2. **Crear una rama nueva** para tu tarea o script asignado (evita trabajar directamente sobre `main`):
   ```bash
   git checkout -b feature/nombre-de-tu-cambio
   ```
3. **Guardar los cambios** y subirlos a GitHub:
   ```bash
   git add .
   git commit -m "Descripción clara de lo que agregaste"
   git push origin feature/nombre-de-tu-cambio
   ```
4. Abre un **Pull Request** en GitHub para que el equipo pueda revisar el código antes de integrarlo a la rama principal.
