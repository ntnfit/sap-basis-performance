export default {
	name: "QUnit test suite for the UI5 Application: ds4.basis.monitor",
	defaults: {
		page: "ui5://test-resources/ds4/basis/monitor/Test.qunit.html?testsuite={suite}&test={name}",
		qunit: {
			version: 2
		},
		sinon: {
			version: 4
		},
		ui5: {
			language: "EN",
			theme: "sap_horizon"
		},
		coverage: {
			only: ["ds4/basis/monitor/"],
			never: ["test-resources/ds4/basis/monitor/"]
		},
		loader: {
			paths: {
				"ds4/basis/monitor": "../"
			}
		}
	},
	tests: {
		"unit/unitTests": {
			title: "Unit tests for ds4.basis.monitor"
		},
		"integration/opaTests": {
			title: "Integration tests for ds4.basis.monitor"
		}
	}
};
