# guardian_del_grimorio_digital

  OBJETVO:
lib/
├── main.dart                 # Punto de entrada
├── core/                     # Cosas genéricas y configuración
│   ├── theme/                # Colores, fuentes (Google Fonts)
│   ├── utils/                # Helpers de fechas, validadores
│   └── constants/            # Strings, Assets paths
│
├── data/                     # La capa de DATOS (El "Cerebro" de guardado)
│   ├── models/               # Modelos separados (Task, Character, Item)
│   │   ├── character_model.dart
│   │   ├── task_model.dart
│   │   └── ...
│   ├── repositories/         # Lógica de guardado/carga
│   │   ├── character_repository.dart  # Guarda/Carga el PJ
│   │   ├── task_repository.dart       # Guarda/Carga tareas
│   │   └── map_repository.dart        # Guarda el grid del mapa
│   └── services/             # Servicios externos
│       └── local_storage_service.dart # Wrapper de SharedPreferences
│
├── logic/                    # GESTIÓN DE ESTADO (El "Corazón")
│   ├── game_provider.dart    # Lógica global (XP, Nivel, Daño)
│   └── task_provider.dart    # Lógica de tareas (Completar, Crear)
│
├── features/                 # Las pantallas divididas por "Módulos"
│   ├── dashboard/            # Pantalla Principal (Hub)
│   ├── character/            # Hoja de personaje, Creación
│   ├── grimorio/             # Calendario, Lista de Tareas
│   ├── map/                  # Bonfire, GameMapScreen
│   ├── projects/             # Gestas y Proyectos
│   └── pomodoro/             # Pantalla de foco
│
└── widgets/                  # Widgets reutilizables (Botones, Loading, Badges)
