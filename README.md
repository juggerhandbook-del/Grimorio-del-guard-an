# guardian_del_grimorio_digital

lib/
├── main.dart                      # Punto de entrada e Inyección de Providers
├── core/                          # Utilidades globales
│   └── constants.dart             # Colores, Estilos de texto
├── data/                          # CAPA DE DATOS (Persistencia y Modelos)
│   ├── models/                    # Tus clases puras
│   │   ├── character_model.dart
│   │   ├── task_model.dart        # Incluye Task, Subtask, Priority
│   │   ├── project_model.dart
│   │   ├── habit_model.dart
│   │   └── item_model.dart
│   └── repositories/              # Encargados de hablar con SharedPreferences
│       ├── character_repository.dart
│       ├── task_repository.dart   # Maneja Tareas, Proyectos y Hábitos
│       └── map_repository.dart    # Maneja el Grid del mapa
├── logic/                         # CAPA LÓGICA (Gestión de Estado - Providers)
│   ├── game_provider.dart         # Lógica del PJ (XP, HP, Nivel, Posición)
│   └── task_provider.dart         # Lógica de Tareas (CRUD, Completar)
└── ui/                            # CAPA VISUAL (Pantallas y Widgets)
    ├── screens/
    │   ├── main_screen.dart       # El "Hub" (ahora mucho más limpio)
    │   ├── character_screen.dart  # Hoja de personaje
    │   ├── map_screen.dart        # GameMapScreen
    │   ├── projects_screen.dart
    │   └── ...
    └── widgets/                   # Widgets reutilizables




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