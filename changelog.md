# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [6.0.0] - 2026-12-03

### Breaking Changes

- cborm 6 is a pure BoxLang module: it requires BoxLang with the `bx-orm` 2 module (Hibernate 7). Adobe ColdFusion is no longer supported; use cborm 5.x. CFML applications run through `bx-compat-cfml`. See [UPGRADING.md](UPGRADING.md).
- All module sources are BoxLang classes (`.bx`), including `ModuleConfig.bx`.
- `newCriteria()` returns a bx-orm `entityCriteria()` builder. The Hibernate criteria API wrappers (`models/criterion/*`), `SQLHelper`, the ORM utilities (`ORMUtilFactory`, `getOrm()`) and `JavaProxyBuilder` are removed.
- `getEntityMetadata()` returns the Hibernate 7 entity persister, which keeps the Hibernate 5 `ClassMetadata` methods mementifier and apps use.
- `idCast()`/`autoCast()` (and the `convert...ToJavaType()` aliases) no longer cast: bx-orm converts values itself.
- `cbstreams` and `cbpaginator` are no longer dependencies. `asStream = true` returns a Java `Stream` read from the database as it is consumed, and the resource handler builds its own pagination block.
- `getAll( sortOrder )` and dynamic finder `sortBy` only accept property names with `asc`/`desc`.
- Dynamic finders rethrow bx-orm's typed `orm.*` errors instead of wrapping them in `HQLQueryException`.

### Features

- New `ORMPostCommit` interception point, announced once an insert, update or delete is committed.
- `c.restrictions`, quantified subqueries and the SQL log on criteria, through bx-orm 2.
- bx-orm criteria events are relayed to ColdBox interceptors.
- New service methods: `findWhereOrFail()`, `firstOrNew()`, `firstOrCreate()`, `updateWhere()`, `getReference()`, `lock()` and `readOnly()`.
- `get()`, `getOrFail()`, `list()`, `executeQuery()`, `findAll()`, `findWhere()` and `findAllWhere()` take an `options` struct passed to bx-orm (`readOnly`, `lock`, `uniqueFirst`, ...).
- `findWhere()` still returns the first of several matches, as in cborm 5; pass `{ uniqueFirst : false }` to make more than one match an `orm.query.nonUnique` error.
- `ActiveEntity` adds `lock()` and `toStruct()`; `getKeyValue()`, `getDirtyPropertyNames()` and `sessionContains()` default to the entity itself.
- Composite ids work with `exists()`, `getAll( id )` and `deleteByID()`.
- Dynamic finders accept id properties (`findAllByIdInList()`).
- `ORMPreFlush` is announced on every flush through bx-orm's `onFlush`/`onAutoFlush` events.
- Entities from `entityNew()`, `entityLoadOrNew()` and `entityLoadOrSave()` are autowired.
- `DynamicProcessor.clearCache()` forgets the compiled dynamic finders.

### Improvements

- HQL entity and property names stay case-insensitive: bx-orm 2 resolves them to their declared case, and dynamic finders accept any case, including in `sortBy`.
- One event handler: `cborm.models.EventHandler`. `BXEventHandler` is a deprecated alias.
- `new()` gets its entity from `entityNew()`, so bx-orm's `postNew` event autowires it and announces `ORMPostNew` once, through the cborm `EventHandler` (set `ormSettings.eventHandling` and `eventHandler`), and `new()` then populates it. The entity is autowired once, and `ORMPostNew` fires before population.
- The `HibernateTransaction` aspect and service transactions ride BoxLang `transaction{}`, and rely on it to roll back (no `request.cbox_aop_transaction` flag).
- `exists()`, `countWhere()`, `deleteWhere()`, `deleteByID()`, `deleteAll()` and `getAll()` run on bx-orm criteria: properties are validated, and bulk deletes flush pending changes first.
- `save()`, `delete()` and `saveAll()` flush every datasource their entities belong to.
- `UniqueValidator` uses an EXISTS query and supports composite ids.
- The dynamic finders' property-name cache and its named lock are gone: names come from bx-orm's metadata, and a compiled finder bx-orm rejects after `ormReload()` is compiled again.
- Code is formatted with the BoxLang formatter (`boxlang format`, BoxLang 1.20+) using `.bxformat.json`, converted from the previous cfformat rules. The `format` and `format:check` scripts and CI cover all module sources and the test harness. `commandbox-cfformat` and the `format:watch` script are removed.

### Fixed

- `getBeanPopulator()`, the cborm 4/5 name of `getObjectPopulator()`, was missing, so code that still calls it (ContentBox) failed with `Invalid method call: getBeanPopulator`.
- Dynamic finders with `InList` / `NotInList` bound the raw list string when the compiled HQL came from the cache.
- HQL injection through `getAll( sortOrder )` and dynamic finder `sortBy`.
- `deleteWhere()` missed unflushed entities.
- `exists()` failed on composite ids.
- `delete()` flushed only the first entity's datasource and `saveAll()` only the service's.
- `VirtualEntityService.deleteAll()` dropped `transactional`, `evictCollection()` returned nothing, and `findAllWhere()`/`new()` were missing arguments of the base service.
- Entity injection `include`/`exclude` matched parts of names (`UserRole` included `User`).
- `executeQuery( asQuery = true )` returned an array when the HQL mentioned `update`, `insert` or `delete`.
- `executeQuery()` passed `ignorecase` to `ormExecuteQuery()`.
- `ActiveEntity.getValidationResult()` was always null, and `isValid( includeFields )` ignored `includeFields`.
- A `new()` nested in an entity's `postNew()` announced `ORMPostNew` twice.
- [BOX-194](https://ortussolutions.atlassian.net/browse/BOX-194) `new()` kept an "in progress" counter in the request scope, shared by every thread of the request (cbq workers, scheduled tasks, `bx:thread`). Parallel `new()` calls failed with `The key [cbormEntityNewInProgress] was not located`, plain `entityNew()` calls in other threads were not autowired, and a counter left behind could stop autowiring for the rest of the request. The counter is gone: every new entity is autowired and announced by bx-orm's `postNew` event.

## [5.1.0] - 2026-09-08

## [5.0.0] - 2026-07-18

### Features

- New `ActiveEntity` method: `validate():ValidationResult` which will validate the entity and return a `ValidationResult` object with all the validation results.

### Improvements

- `when(), unless()` closures now receive the instance as an argument to the closures.
- Added missing `profiles` to the validation methods in the `ActiveEntity`.
- Added missing `ignoreTargetLists` argument to `populatexxx()` methods in all services.

### Fixed

- `isValid()` needs a `this.isValid()` to resolve ambiguity with BIF.
- Fixed lazy dependency initialization when full null support is enabled.
- Fixed SQL projections containing comma-separated function arguments by using array-based SQL assembly.

## [5.0.0] - 2026-07-18

### Features

- BoxLang Prime support

### Updates

- Updated all CI actions
- Updated to include BoxLang BE
- Removed Lucee ORM support, this was in maintenance mode.

## [4.12.1] - 2025-11-13

### Fixed

- Regression Event Handler not implementing interface methods properly for ACF

## [4.12.0] - 2025-11-07

### Added

- Add workflow_dispatch trigger to cron.yml for manual workflow execution
- Duplicate ORM settings for BoxLang-only runtime compatibility
- full var scoping to avoid warnings on IDE

### Fixed

- BOX-163 : Dead code, possible bug, in `entityGivenName` method of `ORMUtilSupport.cfc` not returning Hibernate result and producing a `null` error.
- BoxLang Prime support improvements with defensive coding
- Conditional event handler for Adobe ColdFusion
- Move CFIDE EventHandler interface reference to ACFEventHandler for better ACF isolation
- Drop ACF-only interface annotation for BoxLang Prime support
- More defensive coding for server.coldfusion blocks
- Use @be tag for bx-compat-cfml in BoxLang server tests

## [4.11.0] - 2025-09-11

### Added

- Lots of documentation links
- Dependabot
- Copilot instructions

### Updates

- Updated all github actions

## [4.10.0] - 2025-06-03

### Added

- Adobe 2025 Certification
- BoxLang BE Tests

### Fixed

- Concurrency fix for restrictions overlapping under high loads

## [4.9.0] - 2025-04-09

### Added

- More BoxLang Compats

### Removed

- Old HIbernate 3 support

## [4.8.0] - 2025-04-08

### Added

- Refresh dependencies to new CommandBox standards
- Autocasting in BoxLang is smarter, so just passthrough
- Autotesting engines for each JDK they support

## [4.7.0] - 2025-03-26

### Added

- BoxLang certification and auto-testing

## [4.6.0] - 2025-02-19

### Fixed

- [CBORM-37](https://ortussolutions.atlassian.net/browse/CBORM-37) - Fixed issue on `PostLoad` event handler for multi-datasource entities
- Removal of old deprecated engines

### Added

- BoxLang auto-testing
- Added several flow helpers to `ActiveEntity`:
  - `peek( closure )` to allow for peeking into the building process.  Pass in your closure that receives the entity and interact with it.
  - `when( boolean, successClosure, failureClosure )` that you can use to build functional entities without the use of if statements.
  - `unless( boolean, successClosure, failureClosure )` that you can use to build functional entities without the use of if statements. The opposite of `when()`.
  - `throwIf( boolean, type, [message], [detail] )` that you can use to throw an exception if a condition is met.
  - `throwUnless( boolean, type, [message], [detail] )` that you can use to throw an exception if a condition is not met.

## [4.5.0] - 2024-06-25

### Added

- Tons of updates to automated testing.
- Automated tewsting for Lucee 6 as experimental, since it's broken.
- Automated testing for Adobe 2023.

### Changed

- The way support for the orm utilities are created and stored.
- Changed the way of creating base criteria queries due to Adobe bug.

### Fixed

- Lucee Hibernate version was incorrect
- Lucee detection of transaction was incorrect
- SQL Helper not using the appropriate engine helper

## [4.4.0] - 2023-04-19

### Added

- Github Actions updated
- Github support files
- ColdBox 7+ automated testing
- More test scenarios and test cleanups

## [v4.3.2] => 2022-NOV-17

### Fixed

- Removal of `lazy` annotations that conflict with cb7 lazy properties

## [v4.3.1] => 2022-NOV-16

### Fixed

- Updated `processState()` to `announce()` on all tests

## [v4.3.0] => 2022-NOV-16

### Changed

- Updated `processState()` to `announce()` to stay compliant

## [v4.2.0] => 2022-NOV-16

### Changed

- Updated `announceInterception()` to `announce()` to stay compliant

## [v4.1.0] => 2022-NOV-10

### Changed

- Updated the way the populator is retrieved so we can be forwards compatible

## [v4.0.0] => 2022-OCT-10

### Added

- Upgraded all dependencies to major bumps

### Changed

- Dropped ACF2016 Support

## [v3.9.0] => 2022-AUG-10

### Added

- New `when( boolean, success, fail )` fluent construct for `ActiveEntity`, `VirtualEntityService` and the `BaseORMService` to allow for fluent chaining of operations on an entity or it's service.
- Migration to new ColdBox Virtual App Testing approaches
- Removed unecessary on load logging to increase performance
- Hibernate 5.4 on Lucee experimental testing

### Fixed

- `countWhere()` invalid SQL exception if no arguments are provided: <https://github.com/coldbox-modules/cborm/pull/54>

## [v3.8.0] => 2022-MAR-09

### Fixed

- CBORM-32 - Non-Primary DSN Entities not found. Multi-datasource discovery of entities using virtual services and active entity. This was a regresion since version 1.5. This brings back multi-datasource support for active entity, and virtual entity services. <https://github.com/coldbox-modules/cborm/pull/52>
- Detached `Subqueries` was marked as a singleton when indeed it was indeed a transient. This could have created scoping issues on subquery based detached criteria building.
- Varscoping issues in `BaseBuilder` detached projections
- `DetachedCriteriaBuilder` was not passing the `datasource` to native criteria objects

### Added

- Root `docker-compose.yml` to startup MySQL, or PostgreSQL in docker, for further hacking and testing.
- Java proxy caching to avoid Lucee OSGi issues and increase Java object building performance
- New method in the BaseOrmService: `buildJavaProxy()` which leverages our `JavaProxyBuilder`
- Lazy loading of SQL Helper in criteria queries
- New module template guidelines and CI
- Leverage WireBox aliases for contstruction of internal objects
- Tons of internal docs and links to hibernate docs

## [v3.7.0] => 2022-JAN-13

### Added

- [CBORM-29](https://ortussolutions.atlassian.net/browse/CBORM-29) Allow SQL projections to be functions containing commas

## [v3.6.0] => 2022-JAN-10

### Added

- Removed usage of interface on DSL. Causes more issues than anything with multiple engines.

### Changed

- Renamed default object DSL

## [v3.5.1] => 2022-JAN-10

### Fixed

- Removed usage of interface on DSL. Causes more issues than anything with multiple engines.

## [v3.5.0] => 2021-DEC-16

### Fixed

- [CBORM-20](https://ortussolutions.atlassian.net/browse/CBORM-20) ActiveEntity `evict()` had the wrong method and arguments delegated to the parent class.
- [CBORM-9](https://ortussolutions.atlassian.net/browse/CBORM-9) ACF2021 - org.hibernate.SessionFactory.getAllClassMetadata is no longer supported

### Improved

- [CBORM-14](https://ortussolutions.atlassian.net/browse/CBORM-14) Inline datasource discovery in base orm service to get a performance boost
- [CBORM-13](https://ortussolutions.atlassian.net/browse/CBORM-13) virtual entity service double creating the orm utility, use the parent one instead of duplicating the effort
- [CBORM-12](https://ortussolutions.atlassian.net/browse/CBORM-12) Lazy load the getORMUtil() and use it only when required.

### Added

- [CBORM-22](https://ortussolutions.atlassian.net/browse/CBORM-22) New orm util support method: setupHibernateLogging() thanks to michael born
- [CBORM-19](https://ortussolutions.atlassian.net/browse/CBORM-19) Added a `isInTransaction()` util helper method to all the orm services.
- [CBORM-18](https://ortussolutions.atlassian.net/browse/CBORM-18) New ORM events based on Hibernate 5.4 Events: `ORMFlush, ORMAutoFlush, ORMPreFlush, ORMDirtyCheck, ORMEvict, and ORMClear`
- [CBORM-17](https://ortussolutions.atlassian.net/browse/CBORM-17) Hibernate 5.4 support for lucee new extension
- [CBORM-16](https://ortussolutions.atlassian.net/browse/CBORM-16) Adobe 2021 support and testing automations
- [CBORM-15](https://ortussolutions.atlassian.net/browse/CBORM-15) Migration to github actions
- [CBORM-11](https://ortussolutions.atlassian.net/browse/CBORM-11) Allow Criteria Builder Get() and getOrFail() Methods to Return Projection List Properties
- [CBORM-21](https://ortussolutions.atlassian.net/browse/CBORM-21) New cfformating rules

### Compatibility

- If you upgrade your lucee ORM extension to use Hibernate 5.4, all positional paramters in HQL using `?` has been deprecated. You will have to use the `?x` approach where `x` is a number according to the position in the sql:

```sql
// Old Syntax
select p
from Person p
where p.name like ? and p.isStatus = ?

// New Syntax
select p
from Person p
where p.name like ?1 and p.isStatus = ?2
```

## [v3.4.0] => 2021-APR-27

### Added

- Support for Adobe 2021 on resource loader

## [v3.3.0] => 2021-APR-27

### Added

- New `eventPrefix` setting so you can prefix the resource REST CRUD events with whatever you like.
- Useful exceptions when `results` struct does not have the required keys
- Ability to override the name of the method to use for persistence on the ORM services. Using the `variables.saveMethod` property or the `savemethod` argument.
- Ability to override the name of the method to use for deleting entities on the ORM services. Using the `variables.deleteMethod` property or the `deleteMethod` argument.
- cbSwagger docs

### Changed

- Added ACF2016 compatibilities on elvis operator which sucks on ACF2016
- Avoid using member function son some arrays to allow for working with Java arrays

## [v3.2.1] => 2021-MAR-31

### Fixed

- Wrong object to get the event handler manager when doing execute query calls

## [v3.2.0] => 2021-MAR-31

### Added

- Exposed a `getSQLHelper()` from criterias to allow for usage of formmatting of sql
- New interception points: `beforeOrmExecuteQuery, afterOrmExecuteQuery` from the base orm service: `executeQuery()` method

### Fixed

- Moved `afterCriteriaBuilderList` event before results conversions

## [v3.1.0] => 2021-MAR-30

### Added

- Env templates using new lucee bundles and mysql 8 support
- New interception point: `afterCriteriaBuilderGet`, `beforeCriteriaBuilderGet` called after/before criteria `get()` calls

### Fixed

- Fixed http to https for downloads
- Fixed watcher pathing

## [v3.0.0] => 2021-FEB-12

### Added

- [<a href='https://ortussolutions.atlassian.net/browse/CBORM-3'>CBORM-3</a>] - Updated cbValidation to v3 to suppport cbi18n v2
- [<a href='https://ortussolutions.atlassian.net/browse/CBORM-4'>CBORM-4</a>] - asQuery update to default it to false
- [<a href='https://ortussolutions.atlassian.net/browse/CBORM-5'>CBORM-5</a>] - Document v3 variant in the docs

## Improved

- [<a href='https://ortussolutions.atlassian.net/browse/CBORM-6'>CBORM-6</a>] - Source code cleanups by applying formatting rules

### Fixed

- [<a href='https://ortussolutions.atlassian.net/browse/CBORM-2'>CBORM-2</a>] - isDirty() not working with ActiveEntity due to missing entity passed

## [v2.6.0] => 2020-NOV-25

### Added

- Entities are now created, auto-wired and THEN populated when using the `new()` method instead of being auto-wired after population.
- Made `processEntityInjection()` public on the ORM Event Handler so it can be reused in other locations
- `processEntityInjection()` returns the passed entity so you can do chaining
- `getOrFail()` now includes in the `extendedInfo` the actual entity that caused the exception
- Formatting according to new rules
- Updated changelogs to new standards
- Added auto-publishing of changelogs to github
- Pinning to ColdBox 6 for base testing
- ColdBox 6 graceful shutdowns for tests
- Base Test Case for all tests for faster executions and cleanup due to base reusability

### Fixed

- Typo on `ORMUtilSupport` when detecting datasources, if you passed a default it would never be used
- `postNew` was not using the actual entity name so we where hitting performance on lookups for name
- compose relationships was `false` for resource handler and it needed to be `true`
- Increased timeouts for tests, due to Adobe issues with long compile times in latest patch levels that suck!
- Unique validator test was clearing the full app scope and trigger multiple testing issues

## [v2.5.0] => 2020-APR-20

- `Features` : Introduction of the automatic resource handler for ORM Entities based on ColdBox's 6 resources and RestHandler
- `Improvement` : Natively allow for nested transactions and savepoints by not doing preemptive transaction commits when using transactions.
- `Bug` : Fix on `getOrFail()` where if the id was 0, it would still return an empty object.
- `Task` : Added formatting via cfformat

## [v2.4.0] => 2020-JAN-31

- `Feature` : Upgraded to `cbValidation` 2.0.0
- `Feature` : Updated the unique validator to match 2.0.0 standards
- `Feature` : Upgraded to `mementifier` 2.0.0

## [v2.3.0]

- `improvement` : In `executeQuery()` Determine if we are in a UPDATE, INSERT or DELETE, if we do, just return the results instead of a stream or query as the result is always numeric, the rows that were altered.
- `bug` : Fixed `asStream` typo on `executeQuery()`
- `bug` : Missing ACF2016 compat on tests

## [v2.2.1]

- `bug` : virtual entity service still had `entity` required for casting methods

## [v2.2.0]

- `Feature`: New function for criteria query `when( boolean, target )` that you can use to build functional criterias without the use of if statements.


    newCriteria()
        .when( isBoolean( arguments.isPublished ), function( c ){
                // Published bit
            c.isEq( "isPublished", isPublished );
            // Published eq true evaluate other params
            if( isPublished ){
                c.isLt( "publishedDate", now() )
                .$or( c.restrictions.isNull( "expireDate" ), c.restrictions.isGT( "expireDate", now() ) )
                .isEq( "passwordProtection","" );
            }
        } )
      .when( !isNull( arguments.showInSearch ), function( criteria ){
              c.isEq( "showInSearch", showInSearch );
       } )
      .list()

- `Feature`: Missing `nullValue()` is BaseBuilder class
- `Feature`: Added new criteria query `peek( closure )` function to allow for peeking into the building process.  Pass in your closure that receives the criteria and interact with it.
- `Feature`: Added a `validateOrFail()` to the active entity, which if the validation fails it will throw an exception or return back to you the same entity validated now.
- `Improvement`: Better documentation for `deleteById()` since it does bulk deletion, which does not do any type of cascading.
- `Improvement`: `isValid()` in active entity missing `includeFields` argument
- `Improvement`: Timeout hints for criteria builder
- `Improvement`: Updated exception type for criteria builder `get()`
- `Bug`: ACF2016 issues with elvis operator.
- `Bug`: `getOrFail()` had an invalid throw statement

## [v2.1.0]

- Change `populate()` in ActiveEntity so the target is the last argument so you can just pass a struct as the first argument [#29](https://github.com/coldbox-modules/cborm/issues/29)
- Make the `save()` operation return the saved entity or array of entities instead of the BaseORM service [#28](https://github.com/coldbox-modules/cborm/issues/28)

## [v2.0.0]

### Compatibility Updates

- You will need to move the `orm` configuration structure in your `config/ColdBox.cfc` to the `moduleSettings` struct and rename it to `cborm` to standardize it to module settings.

```js
moduleSettings = {

	cborm = {
		inject = {
			enabled = true,
			includes = "",
			excludes = ""
		}
	}

};
```

- `deleteByQuery()` reworked entirely to do native bulk delete queries.  It now also returns the number of records removed
- The `evict()` method was renamed to `evictCollection()` to better satisfy the same contract in hibernate
- The `evictEntity()` method was renamed to `evict()` to better satisfay the same contract in hibernate
- Removed `byExample` on many listing methods

### General Updates

- **Mementifier** is now a dependency for cborm (www.forgebox.io/view/mementifier), which can be used for producing state out of ORM entities for auditing or building JSON Api's.
- **cbStreams** is now a dependency for cborm (www.forgebox.io/view/cbstreams), all criteria queries and major listing methods support the return of streams instead of array of objects
- Full Null Support
- Performance update on creating active entities as datasource discovery has been reworked
- Updated build process to latest in Ortus template
- Dropped Railo, Lucee 4.5, ACF11 support
- More direct scoping for performance updates
- Optimized EventHandler so it is lighter and quicker when doing orm injections
- Documented all functions with extra examples and notes and hibernate references
- ColdBox 5 and 4 discrete ORM Injection DSLs

### Criteria Queries

- They have been adapted to work with Hibernate 3, 4 and 5
- New fail fast method for `get()` -> `getOrFail()` to throw an entity not found exception
- New alias methods for controlling the result transformations `asStruct(), asStream(), asDistinct()` that will apply result transformers for you instead of doing `.resultTransformer( c.ALIAS_TO_ENTITY_MAP )`, whish is long and boring, or return to you a java stream via cbStreams.
- When calling native restrictions, no more reflection is used to discover the restriction type thus increasing over 70% in performance when creating criteria queries
- You can now negate any criteria restriction by prefixing it with a `not`.  So you can do: `.notEq(), notBetween(), notIsNull(), notIsIn()` and much more.
- The `list()` method has a new `asStream` boolean argument that if true, will return the results as a cbStream. ((www.forgebox.io/view/cbStreams))
- New Methods: `idCast()` and `autoCast()` added for quick casting of values
- New method: `queryHint()` so you can add your own vendor specific query hints for optimizers.
- New method: `comment( string )` so you can add arbitrary comments to the generated SQL, great for debugging
- `sqlRestriction()` deprecated in favor of the shorthand notation: `sql()`
- The `sql()` restriction now supports binding positional parameters. You can pass them in an array and we will infer the types: `sql( "id = ? and isActive = ?", [ "123", true ] )`.  Or you can pass in a struct of `{value:"", type:""}` instead:

```js
restrictions.sql( "userName = ? and firstName like ?", [
	{ value : "joe", type : "string" },
	{ value : "%joe%", type : "string" }
] );
```

The available types are the following which match the Hibernate Types

```js
this.TYPES = {
	"string" 		: "StringType",
	"clob"			: "ClobType",
	"text"			: "TextType",
	"char"			: "ChareacterType",
	"boolean" 		: "BooleanType",
	"yesno" 		: "YesNoType",
	"truefalse"		: "TrueFalseType",
	"byte" 			: "ByteType",
	"short" 		: "ShortType",
	"integer" 		: "IntegerType",
	"long" 			: "LongType",
	"float"			: "FloatType",
	"double" 		: "DoubleType",
	"bigInteger"	: "BigIntegerType",
	"bigDecimal"	: "BigDecimalType",
	"timestamp" 	: "TimestampType",
	"time" 			: "TimeType",
	"date" 			: "DateType",
	"calendar"		: "CalendarType",
	"currency"		: "CurrencyType",
	"locale" 		: "LocaleType",
	"timezone"		: "TimeZoneType",
	"url" 			: "UrlType",
	"class" 		: "ClassType",
	"blob" 			: "BlobType",
	"binary" 		: "BinaryType",
	"uuid" 			: "UUIDCharType",
	"serializable"	: "SerializableType"
};
```

- Detached Criteria builder now has a `maxResults( maxResults )` method to limit the results by
- Detached Criteria sql projections now take aliases into account
- SQL Projections and SQL Group By projections now respect aliases

### Base ORM Service

- New Fail fast methods: `getOrFail() proxies to get(), findOrFail() proxies to findIt()` that if not entity is produced will throw a `EntityNotFound` exception
- All listing methods can now return the results as a cbStream by passing the `asStream` boolean argument.
- Removed `criteriaCount(), criteriaQuery()` from BaseService, this was the legacy criteria builder approach, please use `newCriteria()` instead.
- Update `getEntityGivenName` to support ACF2018
- Lazy loading `BeanPopulator` for performance on creations
- Lazy loading `ORMEventHandler` for performance on creations
- Lazy loading `restrictions` for performance on creations
- Base service can now be initialized with a `datasource`, or uses the default one declared
- Added optional `datasource` to many listing methods
- Added consistency on querying options to all major functions to include `ignoreCase, sorting and timeouts`.
- Added ability to `getAll()` to retrieve read only entities using the `readOnly` argument.
- The `getAll()` method has a new `properties` argument that if passed will allow you to retrieve an array of structs according to the passed in properties.
- New method: `idCast( entity, id )` to auto cast your entity `id` value to java type automatically for you, no more javacasting
- New method: `autoCast( entity, propertyName, value )` to auto cast any value for any entity property automatically, no more javacasting.
- New method: `getKeyValue( entity )` which will give you the value of the entity's unique identifier
- New method: `isDirty( entity )` which will let you know if the entity has dirty values or has its values changed since loaded from the db
- New method: `getEntityMetadata( entity )` which will return to you the hibernate's metadata for a specific entity.
- `getPropertyNames()` argument of `entityname` renamed to `entity` to allow not only for a name but an actual entity as well.
- `getTableName()` argument of `entityname` renamed to `entity` to allow not only for a name but an actual entity as well.
- `getKey()` argument of `entityname` renamed to `entity` to allow not only for a name but an actual entity as well.
- ORM Encapsulation of hibernate metadata retrieval via `getEntityMetadata()`
- `deleteByQuery()` reworked entirely to do native bulk delete queries.  It now also returns the number of records removed
- `deleteWhere()` missing flush argument, added datasource as well
- New properties: `wirebox` : a WireBox reference already injected, `logger` : a prepared logger for the class, `datasource` The default datasource or constructed datasource for the class.
- Logging of all activity now available via the `debug` level, even for dynamic methods.
- Refactored all dynamic finders and counters to their own class, which improves not only performance but weight of orm service based entities.
- All dynamic method calls can now return cbStreams as the results
- All dynamic method calls accept a structure as an argument or named as `options` that can have the following keys now:

```json
{
	ignoreCase 	: boolean (false)
	maxResults 	: numeric (0)
	offset     	: numeric (0)
	cacheable  	: boolean (false)
	cacheName  	: string (default)
	timeout    	: numeric (0)
	datasource 	: string (defaults)
	sortBy     	: hql to sort by,
	autoCast   	: boolean (true),
	asStream	: boolean (false)
}

results = ormservice.findByLastLoginBetween( "User", "01/01/2008", "11/01/2008", { sortBy="LastName" } );
```

- All dynamic finders/counters values are autocasted, you no longer need to cast the values, we will do this for you. You can turn it off via the `autocast:false` in the options to the calls.#

## [Virtual Entity Service]

Remember this entity extends Base Service, so we get all the features above plus the following:

### Active Entity

Remember this entity extends the Virtual Service, so we get all the features above plus the following:

- Faster creation speeds due to lazy loading of dependencies and better datasource determination.
- `refresh(), merge(), evict()` refactored to encapsulate login in the base orm service and not itself

## 1.5.0

- Performance improvements for criteria building as we now build up the dialect and support structs
- ACF 2018 Support via Hibernate 5
- Update to leverage new module template schema
- Updated readme from old text

## 1.4.0

- ColdBox 5 Support
- Dependency updates
- Some syntax updates
- Fix `getKey()` return typing to allow composite keys: <https://github.com/coldbox-modules/cborm/pull/21>
- Update to module standard template
- Updated dependencies

## 1.3.0

- Pass the target value as the rejected value for Unique validator
- Travis Updates
- Dependency updates
- Lucee 5 exceptions on ORM Util due to abstract keyword

## 1.2.2

- Travis updates
- COLDBOX-460 Dynamic finders fixed by always adding datasource attribute to hql query
- Fixes an interface error on AC11 startup

## 1.2.1

- Fixed box.json version number

## 1.2.0

- BaseORMService.merge doesn't seem to merge entities back into session #10
- Variable scoping in SQLHelper.cfc bug #9
- Update build process to leverage Travis
- Updated `cbvalidation` to v1.1.0
- Build cleanup
- Replaced `StringBuffer` with `StringBuilder` for performance

## 1.1.0

- Updated cbvalidation dependency
- Prevent conditionals from being stripped from property names
- Updated build for api docs and commandbox usage for dependencies
- ORM Unique validation not working

## 1.0.2

- updates to all dependencies
- production ignore lists

## 1.0.1

- <https://ortussolutions.atlassian.net/browse/CCM-15> CF11Compat - arrayContainsNoCase() Is not a function
- Lucee support

## 1.0.0

- Create first module version

[4.4.0]: https://github.com/coldbox-modules/cborm/compare/13af593fa8a7bf2c4396e9be9d0dd0bb6899e935...v4.4.0
[unreleased]: https://github.com/coldbox-modules/cborm/compare/v6.0.0...HEAD
[6.0.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v6.0.0
[5.1.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v5.1.0
[5.0.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v5.0.0
[4.12.1]: https://github.com/coldbox-modules/cborm/compare/HEAD...v4.12.1
[4.12.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v4.12.0
[4.11.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v4.11.0
[4.10.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v4.10.0
[4.9.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v4.9.0
[4.8.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v4.8.0
[4.7.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v4.7.0
[4.6.0]: https://github.com/coldbox-modules/cborm/compare/HEAD...v4.6.0
[4.5.0]: https://github.com/coldbox-modules/cborm/compare/0c00ca878b2563eac9150614f656ccaeb1a350be...v4.5.0
