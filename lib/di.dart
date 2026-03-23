import 'data/implementations/local/app_database.dart';

// --- Entities ---
import 'domain/entities/feast.dart';

// --- Mappers ---
import 'data/implementations/mapper/feast_mapper.dart';
import 'data/implementations/mapper/recipe_mapper.dart';
import 'data/implementations/mapper/ingredient_mapper.dart';
import 'data/implementations/mapper/cooking_step_mapper.dart';
import 'data/implementations/mapper/shopping_item_mapper.dart';
import 'data/implementations/mapper/personal_note_mapper.dart';

// --- API ---
import 'data/implementations/api/feast_api.dart';
import 'data/implementations/api/recipe_api.dart';
import 'data/implementations/api/ingredient_api.dart';
import 'data/implementations/api/cooking_step_api.dart';
import 'data/implementations/api/shopping_api.dart';
import 'data/implementations/api/personal_note_api.dart';

// --- Repositories ---
import 'data/implementations/repositories/feast_repository.dart';
import 'data/implementations/repositories/recipe_repository.dart';
import 'data/implementations/repositories/shopping_repository.dart';
import 'data/implementations/repositories/personal_note_repository.dart';

// --- ViewModels ---
import 'viewmodels/feasts/feast_list_viewmodel.dart';
import 'viewmodels/recipes/recipe_viewmodel.dart';
import 'viewmodels/shopping/shopping_viewmodel.dart';
import 'viewmodels/notes/personal_note_viewmodel.dart';
import 'viewmodels/cooking/cooking_viewmodel.dart';
import 'viewmodels/profile/profile_viewmodel.dart';

// =============================================================================
// REPOSITORY FACTORY BUILDERS
// =============================================================================

FeastRepository buildFeastRepository() {
  final db = AppDatabase.instance;
  return FeastRepository(
    feastApi: FeastApi(database: db),
    recipeApi: RecipeApi(database: db),
    ingredientApi: IngredientApi(database: db),
    cookingStepApi: CookingStepApi(database: db),
    mapper: FeastMapper(),
    database: db,
  );
}

RecipeRepository buildRecipeRepository() {
  final db = AppDatabase.instance;
  return RecipeRepository(
    recipeApi: RecipeApi(database: db),
    ingredientApi: IngredientApi(database: db),
    cookingStepApi: CookingStepApi(database: db),
    mapper: RecipeMapper(),
    database: db,
  );
}

ShoppingRepository buildShoppingRepository() {
  final db = AppDatabase.instance;
  return ShoppingRepository(
    api: ShoppingApi(database: db),
    mapper: ShoppingItemMapper(),
  );
}

PersonalNoteRepository buildPersonalNoteRepository() {
  final db = AppDatabase.instance;
  return PersonalNoteRepository(
    api: PersonalNoteApi(database: db),
    mapper: PersonalNoteMapper(),
  );
}

// =============================================================================
// VIEWMODEL FACTORY BUILDERS
// =============================================================================

ProfileViewModel buildProfileVM() {
  return ProfileViewModel(
    feastRepo: buildFeastRepository(),
    noteRepo: buildPersonalNoteRepository(),
  );
}

// FIX: Nhận profileVM để wire reactive stats
FeastListViewModel buildFeastListVM(ProfileViewModel profileVM) {
  return FeastListViewModel(repo: buildFeastRepository())
    ..profileVM = profileVM;
}

RecipeViewModel buildRecipeVM() {
  return RecipeViewModel(repo: buildRecipeRepository());
}

ShoppingViewModel buildShoppingVM() {
  return ShoppingViewModel(repo: buildShoppingRepository());
}

// FIX: Nhận profileVM để wire note count realtime
PersonalNoteViewModel buildPersonalNoteVM(String feastId, ProfileViewModel profileVM) {
  return PersonalNoteViewModel(
    repo: buildPersonalNoteRepository(),
    feastId: feastId,
    profileVM: profileVM,
  );
}

CookingViewModel buildCookingVM(Feast feast) {
  return CookingViewModel(feast: feast);
}
