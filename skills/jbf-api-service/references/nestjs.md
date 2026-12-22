# NestJS

Checked on 2026-12-22: NestJS 12 is the latest major, and the 11 line is still maintained. The docs site failed to serve several pages that day, so check the names below against the installed version's docs before relying on them.

NestJS is opinionated: modules, providers resolved by dependency injection, controllers, and a request pipeline of middleware, guards, interceptors, pipes and exception filters. Follow its structure rather than layering another one on top. It runs on Express by default (`@nestjs/platform-express`) or on Fastify (`@nestjs/platform-fastify`); find which, because middleware and request objects differ.

## Shape of an app

- One **module** per feature (`OrdersModule`) with its controller, service and data providers; shared infrastructure (config, database) in its own modules, imported where needed.
- **Controllers** stay thin: decorators for route, params and body; call the service; return the result. Status codes with `@HttpCode` where the default (`201` for POST, `200` otherwise) is wrong; `Location` with `@Header` or the response object.
- **Services** are `@Injectable()` providers holding the rules. Inject dependencies through constructors.
- Config through `@nestjs/config` with a validation schema, so startup fails on a missing setting.
- Call `app.enableShutdownHooks()` in `main.ts` so `SIGTERM` runs `onModuleDestroy` and `onApplicationShutdown` hooks that close pools.

## Validation

The usual setup is DTO classes with `class-validator` decorators and a global `ValidationPipe`:

```ts
app.useGlobalPipes(new ValidationPipe({
  whitelist: true,              // strip properties without decorators
  forbidNonWhitelisted: true,   // or reject them; pick per the contract
  transform: true,              // turn payloads into DTO instances and convert primitives
}));
```

Projects using Zod use a Zod pipe instead; follow the project. Nested objects need `@ValidateNested()` and `@Type(() => Child)`, or they aren't validated.

## Errors

Throw Nest's built-in HTTP exceptions (`NotFoundException`, `ConflictException`) from controllers, or throw your own domain errors from services and map them in one global **exception filter** (`@Catch()`, registered with `app.useGlobalFilters` or the `APP_FILTER` provider) that writes the contract's Problem Details body. The default filter returns Nest's own `{ statusCode, message }` shape, which won't match a Problem Details contract, so replace it. Log unknown errors in the filter and return a generic `500`.

## Auth

Authentication and permission checks go in **guards** (`@UseGuards`, or global with `APP_GUARD`), which run before pipes and handlers. Ownership checks against the resource still happen in the service.

## OpenAPI

`@nestjs/swagger` builds the spec from controllers and DTOs (`DocumentBuilder`, `SwaggerModule.createDocument`); its CLI plugin reads types and comments so fewer `@ApiProperty` decorators are needed. Write the document to a file and commit it; check which OpenAPI version the installed version emits.

## Testing

`Test.createTestingModule({ imports: [AppModule] })` builds the app with providers you can override (`.overrideProvider(PaymentsClient).useValue(fake)`); `createNestApplication()` then `init()` gives an app that supertest drives through `app.getHttpServer()`. Apply the same global pipes and filters as `main.ts` (put them in a shared setup function) or the tests won't see the real validation and error shape.
