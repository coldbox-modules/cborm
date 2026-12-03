component extends="tests.resources.BaseTest" {

	function beforeTests(){
		super.beforeTests();
		// Load our test injector for ORM entity binding
	}

	function setup(){
		variables.testUserID = "88B73A03-FEFA-935D-AD8036E1B7954B76";
	}

	function testInjection(){
		var user = entityLoad( "ActiveUser", testUserID, true );
		// debug( user );
		assertTrue( isObject( user.getWireBox() ) );
	}

	function testPostNewIsAnnouncedOnceByTheService(){
		recordPostNew();

		var service = new cborm.models.BaseORMService();
		service.setEventHandling( true );
		var user = service.new( entityName = "User", properties = { firstName : "unit", lastName : "test" } );

		// Announced once, by bx-orm's postNew event from entityNew()
		expect( request.cbormPostNewEvents.toArray() ).toBe( [ "User" ] );
		expect( user.getFirstName() ).toBe( "unit" );
	}

	/**
	 * Record the entity names announced with ORMPostNew from now on in this request, and return the list.
	 * One listener is registered per test run (request), so the specs do not see each other's events.
	 */
	private function recordPostNew(){
		if ( !request.keyExists( "cbormTestPostNewListener" ) ) {
			request.cbormTestPostNewListener = true;
			getController()
				.getInterceptorService()
				.listen( function( event, data ){
					if ( request.keyExists( "cbormPostNewEvents" ) ) {
						request.cbormPostNewEvents.add( data.entityName );
					}
				}, "ORMPostNew" );
		}
		request.cbormPostNewEvents = createObject( "java", "java.util.concurrent.CopyOnWriteArrayList" ).init();
		return request.cbormPostNewEvents;
	}

	function testServiceNewAutowiresOnce(){
		var service = new cborm.models.BaseORMService();
		var probe   = service.new( entityName = "NewProbe", properties = { label : "once" } );

		expect( isObject( probe.getWireBox() ) ).toBeTrue();
		// bx-orm's postNew event autowires; new() does not autowire a second time
		expect( probe.getDICount() ).toBe( 1 );
		expect( probe.getLabel() ).toBe( "once" );
	}

	function testNestedServiceNewInPostNew(){
		var events             = recordPostNew();
		request.newProbeNested = true;

		var probe = new cborm.models.BaseORMService().new( "NewProbe" );

		expect( isObject( request.newProbeNestedEntity ) ).toBeTrue();
		expect( probe.getDICount() ).toBe( 1 );
		// Each entity is announced exactly once
		expect( events.filter( ( name ) => name == "NewProbe" ).len() ).toBe( 1 );
		expect( events.filter( ( name ) => name == "Category" ).len() ).toBe( 1 );
	}

	function testServiceNewInThreadsSharingTheRequest(){
		// BOX-194: threads of one request (cbq workers, scheduled tasks, bx:thread) share its request scope
		var events           = recordPostNew();
		request.box194Errors = createObject( "java", "java.util.concurrent.CopyOnWriteArrayList" ).init();
		request.box194Probes = createObject( "java", "java.util.concurrent.CopyOnWriteArrayList" ).init();
		var names            = [];
		for ( var t = 1; t <= 4; t++ ) {
			names.append( "box194_#t#" );
			thread name="box194_#t#" {
				var service = new cborm.models.BaseORMService();
				for ( var i = 1; i <= 25; i++ ) {
					try {
						var probe = service.new( entityName = "NewProbe", properties = { label : "thread" } );
						request.box194Probes.add( probe );
					} catch ( any e ) {
						request.box194Errors.add( e.message );
					}
				}
			}
		}
		thread action="join" name="#names.toList()#";

		expect( request.box194Errors.toArray() ).toBeEmpty();
		expect( request.box194Probes.size() ).toBe( 100 );
		for ( var probe in request.box194Probes ) {
			expect( isObject( probe.getWireBox() ) ).toBeTrue();
			expect( probe.getDICount() ).toBe( 1 );
		}
		expect( events.filter( ( name ) => name == "NewProbe" ).len() ).toBe( 100 );
		var leftovers = request.keyArray().filter( ( key ) => key.findNoCase( "cbormEntityNewInProgress" ) );
		expect( leftovers ).toBeEmpty();
	}

	function testPostCommitIsAnnounced(){
		request.cbormPostCommitEvents = [];
		getController()
			.getInterceptorService()
			.listen( function( event, data ){
				request.cbormPostCommitEvents.append( data.entityName & ":" & data.action );
			}, "ORMPostCommit" );

		try {
			transaction {
				var cat = entityNew( "Category" );
				cat.setCategory( "unitTest" );
				cat.setDescription( "postCommit" );
				entitySave( cat );
			}
			expect( request.cbormPostCommitEvents ).toInclude( "Category:insert" );
		} finally {
			queryExecute( "delete from categories where category = 'unitTest'" );
		}
	}

}
