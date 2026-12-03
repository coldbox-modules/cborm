/**
 * Probe for service new() (BOX-194): counts how often WireBox autowires it (onDIComplete), and can run a nested
 * service new() from its own postNew().
 */
component
	persistent="true"
	entityname="NewProbe"
	table="new_probes"
{

	property name="id" fieldType="id" generator="uuid";

	property name="label";

	property name="wirebox" inject="wirebox" persistent="false";

	function onDIComplete(){
		variables.diCount = ( variables.diCount ?: 0 ) + 1;
	}

	function getDICount(){
		return variables.diCount ?: 0;
	}

	function postNew(){
		// When asked, create another entity through a cborm service while this one is being created
		if ( request.keyExists( "newProbeNested" ) && request.newProbeNested ) {
			request.newProbeNested       = false;
			request.newProbeNestedEntity = new cborm.models.BaseORMService().new( "Category" );
		}
	}

}
