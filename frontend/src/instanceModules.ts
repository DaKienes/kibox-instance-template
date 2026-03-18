/**
 * Instance module registrations.
 *
 * Register your modules here. This file overrides the empty
 * core/frontend/src/instanceModules.ts at Docker build time.
 */
import { registerModule, lazyRetry } from "./core/moduleRegistry";
// import { registerDocsModule } from "./core/ui/docsRegistry";

// ── Example Module ─────────────────────────────────────────────

registerModule({
  id: "example",
  routes: [
    {
      path: "/example",
      component: lazyRetry(() => import("./modules/example/ExamplePage")),
    },
  ],
  sidebar: {
    labelKey: "example",
    permission: "example:read",
    pathPrefix: "/example",
    links: [{ to: "/example", labelKey: "example" }],
  },
});

// To add docs for your module:
// registerDocsModule({
//   id: "example",
//   title: "Example",
//   route: "/example/docs",
//   requiredPermissions: ["example:read"],
//   loadSections: () =>
//     import("./modules/example/ExampleDocsPage").then((m) => m.exampleDocsSections),
// });
