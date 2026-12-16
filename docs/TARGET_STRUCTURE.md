# Target Structure

This target follows the feature-layer names shown by
`docs/examples/sample_feature_reference/` and the shared directories in
`01_ARCHITECTURE_SOURCE_OF_TRUTH.md`. The user confirmed central
`lib/data/mock/`, feature-layer folders, and retaining feature-local
`widgets/` and `sections/`. API repository implementations are deferred until
endpoint contracts are supplied.

## Feature template (names and file naming copied from the example)

```text
lib/features/<feature_name>/
├── model/
│   ├── <feature>_model.dart
│   └── <feature>_model.g.dart
├── repo/
│   └── <feature>_repo.dart
├── view/
│   └── <feature>_screen.dart
└── view_model/
    └── <feature>_view_model.dart
```

Example names from the reference:

```text
lib/features/sample_feature_reference/
├── model/
│   ├── sample_profile_model.dart
│   └── sample_profile_model.g.dart
├── repo/
│   └── sample_profile_repo.dart
├── view/
│   └── sample_profile_screen.dart
└── view_model/
    └── sample_profile_view_model.dart
```

## Shared application structure from the architecture source of truth

```text
lib/
├── configs/             # Application environments and global configs
├── data/
│   └── mock/             # All mock data, mock images, and mock repositories
├── features/
│   ├── add_address/
│   ├── addresses/
│   ├── categories/
│   ├── checkout/
│   ├── demo_listing/
│   ├── home/
│   ├── login/
│   ├── notifications/
│   ├── orders/
│   ├── product/
│   ├── product_detail/
│   ├── products_list/
│   ├── profile/
│   ├── reviews/
│   ├── rewards/
│   ├── search/
│   ├── settings/
│   ├── signup/
│   ├── splashscreen/
│   └── wishlist/
├── helpers/
├── l10n/
├── models/
├── providers/
├── services/
├── utils/
└── widgets/
```

`configs/` and the shared layer names above are copied from the architecture
document. `data/mock/` is the user-confirmed central mock location and is also
named in `REMOVE_MOCK_DATA.md`. The repository interface remains in each
feature's `repo/`; mock implementations and data are centralized under
`data/mock/`. The existing global `providers/` layer is the proposed
registration/DI location.

The user selected a typed route table with typed arguments; its precise
representation is to be implemented as typed route names and destination
parameter classes in the existing `utils/routes.dart` location. API endpoint
routes and `data/remote/` are not part of this phase because endpoint contracts
will be provided later.

## Documented layer names

These are copied literally from the architecture and feature workflow:

| Layer | Exact directory name | Responsibility documented in source |
|---|---|---|
| Serializable feature models | `model/` | Feature-specific API models |
| Feature repositories | `repo/` | Feature-specific repositories / API repositories |
| Presentation | `view/` | Screens and widgets |
| State and logic | `view_model/` | ViewModel classes |
| Shared reusable atomic UI | `lib/widgets/` | Globally reusable atomic UI components |
| Global services and utilities | `helpers/`, `services/`, `utils/` | Infrastructure, networking, theme, routing, extensions |

## Placement not specified by the example

The example contains no `data/`, `mock/`, `remote/`, `di/`, or client-template
directory. The user confirmed `lib/data/mock/` as the central mock location.
`lib/data/remote/` and Api implementations remain deferred pending endpoint
contracts. No additional `di/` directory will be introduced; registration will
use the existing documented global `providers/` layer unless implementation
reveals a directly relevant existing DI helper.

The architecture document spells the root config directory `configs/` and
names `app_configs.dart`; the user selected the docs-derived feature-layer
structure. The current source uses `lib/config/app_config.dart`, which will be
normalized to the documented `configs/` name while preserving its current
values until a client configuration is supplied.
