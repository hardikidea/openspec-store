---
name: domain-slices
description: Use when organizing backend code by domain slices rather than technology layers: folders per area of behavior, controllers, services, domain objects, and infrastructure as peers, coordinated by services.
license: MIT
metadata:
  category: architecture
  triggers: [domain-slices, backend-structure, folder-structure, controller, service, domain-object, repository, mapper, ubiquitous-language]
  source: internal
---

# Architecture (Domain Slices)

Organize the backend by domain, not by technology. Each slice is a folder named for one area of behavior. When a folder gets crowded, split it by domain cohesion — a slice may split within an existing slice.

## Workflow

1. Create a folder named for the domain behavior slice rather than a technology layer.
2. Put pure business rules in domain objects and external I/O in `infrastructure/` repositories and mappers.
3. Coordinate each use case in a service, and expose HTTP entry points through a controller.

## Folder shape

```
<slice>/
  <sub_slice>/                     nested slice, same shape
  <name>_controller.ts             controller
  <name>_controller.test.ts        tests sit beside the file they test
  <name>_service.ts                service
  <domain_concept>.ts              domain object
  infrastructure/
    <name>_repository.ts           repository
    <name>_record_mapper.ts        record mapper
    <name>_message_mapper.ts       message mapper
    <other-infrastructure>.ts      other infrastructure
```

## Routes

Expose domain behavior through public routes. Group routes by slice namespace, and separate user-scoped resources from general REST resources:

- User-scoped: resources tied to the signed-in actor.
- General: REST resources not tied to a specific actor.

## Responsibilities

- **Controllers** translate HTTP requests into value objects, call a service, and translate the result back into an HTTP response.
- **Services** are the entry point to the domain. They read as the steps of a use case.
- **Domain objects** contain the domain rules. They answer questions about their own data, so services ask them rather than inspect their fields.
- **Infrastructure** is code that talks to the outside world, plus the files cohesive with it.
  - **Repositories** persist and load value objects from storage. They return the data the domain needs to make decisions. Anything that talks to a database or third-party storage directly is a repository.
    - A repository method does one persistence operation on one domain concept. It may run the storage operation for that concept, scope it to the tenant, convert records through its record mapper, and turn storage constraint failures into outcomes.
    - A repository does not branch on data it read to decide what to write, call another repository or other infrastructure, or apply a domain rule. Those are steps in a service or questions to a domain object.
  - **Record mappers** are pure functions that convert between a record and its domain object, in both directions. Repositories fetch records and use the record mapper to convert them to a domain object for the caller.
  - **Messages** are the shape a domain object takes when it is sent out. A message mapper is a pure function from a domain object to its message, in one direction only. Controllers send messages.

Domain objects and infrastructure are peers. Services connect them.

```
                 Service (coordinates)
            ↓                        ↓
   Domain Objects (pure)    Infrastructure (talks to outside world)
```

## Ubiquitous language

The domain speaks in one ubiquitous language across product, design, and code. Name folders, files, classes, and methods using the shared language so the code mirrors the domain.

## A use case, end to end

Each domain rule is a step in a service. Repositories supply the data those rules decide on:

```
Service.useCase
  stepOne.fetch          load the aggregate with its related entities,
                         if the actor can see it
                         rule: refuse what the actor cannot see
  aggregate.checkRule    rule: refuse if a guard fails
  aggregate.mutate       rule: mutate only when preconditions hold
  repository.persist     write through the aggregate's repository
```

## Non-Negotiable Constraint

Do not organize by technology layer (all controllers in one folder, all services in another). Organize by domain slice first; technology roles are file suffixes within the slice, not top-level folders.

## Anti-Rationalization

| Rationalization | Reality |
|---|---|
| "A controllers/ folder is tidier" | Technology layers hide domain cohesion; slices make one behavior easy to find and change. |
| "Services can call repositories directly" | That is the service's job — but domain rules live in domain objects, not inline in services. |
| "Infrastructure can apply a domain rule" | Infrastructure persists and loads; it never decides domain outcomes. |
