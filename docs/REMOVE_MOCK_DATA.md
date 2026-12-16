# Removing Mock Data for Production API

When the real backend API is ready, follow this checklist to remove all mock data in one step:

1. Delete `lib/data/mock/` (all mock lists and `mock_images.dart`).
2. Delete `lib/data/repositories/mock_catalog_repository.dart`.
3. In `lib/data/repositories/catalog_repository.dart`, set `const bool useMockData = false;`.
4. In `lib/data/providers/catalog_providers.dart`, remove the `mock_catalog_repository.dart` import so `createCatalogRepository()` returns `const ApiCatalogRepository()`.
5. Implement the endpoints in `lib/data/repositories/api_catalog_repository.dart`.
6. Run verification:
   - `fvm flutter analyze`
   - `bash scripts/check_rules.sh`
   - `fvm flutter test`
