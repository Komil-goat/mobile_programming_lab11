# Lab Notes

## Part 1 — Setup

**In `product.json`, find one field that is a number, one that is a list of strings, one that is a nested object and one that is a list of objects.**
- Number: `price` (`9.99`), `weight` (`4`), `rating` (`2.56`), or `id` (`1`).
- List of strings: `tags` (`["beauty", "mascara"]`) and `images`.
- Nested object: `dimensions` (`{"width": 15.14, "height": 13.08, "depth": 22.99}`) and `meta`.
- List of objects: `reviews` (list of review objects with `rating`, `comment`, `date`, `reviewerName`, `reviewerEmail`).

**Change the address to `/products/0`. What status code and body come back?**
Status code `404` and body `{"message":"Product with id '0' not found"}`.

## Part 2 — Models from JSON

**Missing `tags` decision (T6):**
When `tags` is missing from the JSON map, `Product.fromJson` uses `(json['tags'] as List?)?.cast<String>() ?? const []`, so `product.tags` safely defaults to an empty list `[]` instead of crashing.

**What exactly happens if you write `json['price'] as double` and the server sends `10`? Is the error found at compile time or at run time?**
It crashes at run time with a `TypeError` (`type 'int' is not a subtype of type 'double' in type cast`). It is not found at compile time because `json['price']` is `dynamic`, and at run time `jsonDecode` parses `10` without a decimal point as an `int`.

**Why is it better to test `fromJson` with a saved file than with a live request?**
A saved fixture makes tests fast, deterministic, and runnable offline without failing when the network is down or when server data changes.

## Part 4 — Cubit

**Add `?delay=3000` to the list request. Leave the screen during the wait: what would happen without the `isClosed` check?**
Leaving the screen disposes `BlocProvider`, which closes the Cubit. When the 3-second request finishes afterwards, calling `emit` on the closed Cubit throws `StateError: Cannot emit new states after calling close`.

**Why does the test use `isA<…>()` instead of `ProductsLoaded([...])`? What would you add to the state class to compare by value?**
`ProductsLoaded` and `Product` do not override `==` and `hashCode`, so two instances with the same values are only equal if they are the exact same reference. To compare by value, we would override `operator ==` and `hashCode` (using `listEquals` for `products`) on the state and model classes, or use `equatable`.

## Part 5 — Bloc (T15 Cancel observation)

**Temporarily add `delay: 3000` to the search query, search for `phone` and immediately for `laptop`. Record what you saw.**
When searching for `phone` and immediately submitting `laptop`, the loading spinner stays active and `restartable()` cancels the pending `phone` handler. After the 3-second wait, only `laptop` results are emitted and shown on screen; `phone` results never flash or overwrite them.

## Checkpoint Questions

**1. Trace one product from the HTTP response to a row on screen: name every type it passes through (`String`, `Map`, `Product`, state) and the file where each step happens.**
- `lib/data/product_api.dart`: `_get` receives `http.Response`, takes `response.body` (`String`), and decodes it with `jsonDecode` into `Map<String, dynamic>`.
- `lib/models/product_page.dart`: `ProductPage.fromJson` reads `json['products']` (`List<dynamic>`) and passes each item (`Map<String, dynamic>`) to `Product.fromJson`.
- `lib/models/product.dart`: `Product.fromJson` turns the `Map<String, dynamic>` into a typed `Product` (with nested `Dimensions` and `List<Review>`).
- `lib/cubit/products_cubit.dart`: `ProductsCubit.load()` awaits `ProductPage` from `ProductApi` and emits `ProductsLoaded` (a `ProductsState`) containing `List<Product>`.
- `lib/screens/products_screen.dart` & `lib/widgets/product_tile.dart`: `BlocBuilder<ProductsCubit, ProductsState>` switches on `ProductsLoaded` and passes each `Product` to `ProductTile`, which renders the row on screen.

**2. Which errors can `getProducts` meet, and which state does the user see for each?**
- Non-200 status code (e.g. 404 or 500) -> `ApiException('Server answered ${response.statusCode}')` -> `ProductsError`.
- Request timeout after 10 seconds (`TimeoutException`) -> `ApiException('The server took too long to respond. Please try again.')` -> `ProductsError`.
- No network or lost connection (`http.ClientException`) -> `ApiException('No internet connection. Please check your network and try again.')` -> `ProductsError`.
- Invalid JSON body (`FormatException`) -> `ApiException('Received invalid data from the server.')` -> `ProductsError`.
For all of them, the user sees the `ProductsError` view with the readable message and a **Retry** button.

**3. When would you choose a Cubit and when a Bloc? Use your list and your search as the examples.**
- **Cubit** is best when state changes are triggered by straightforward method calls (`load()`, `loadMore()`) without complex event stream coordination, as in the product list (`ProductsCubit`) and product details (`DetailsCubit`).
- **Bloc** is best when user actions are events that benefit from event transformers like `restartable()` to cancel in-flight requests when a new search arrives, as in `SearchBloc`.

**4. What does `restartable()` do, and what would the user see with the default transformer instead?**
`restartable()` cancels the active event handler when a new `SearchSubmitted` event arrives and discards any late emissions from the cancelled run. With the default concurrent transformer, both searches run at the same time; if the earlier search finishes slower than the newer one, its late `emit` overwrites the newer search results with stale results.

**5. Why must widgets never call `http.get` or read a `Map` directly? Give two reasons.**
1. **Type safety and maintainability:** Reading raw `Map<String, dynamic>` in widgets scatters key strings and type casts across the UI, making typos and `int`/`double` or `null` mismatches crash at run time while rendering. Models validate and convert JSON in one place (`fromJson`).
2. **Testability and separation of concerns:** Widgets that call `http.get` mix UI with network and error logic and cannot be unit-tested offline. Keeping HTTP inside `ProductApi` and state inside Cubit/Bloc lets widgets stay pure state renderers and lets tests run offline with `MockClient` and `blocTest`.
