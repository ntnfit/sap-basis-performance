import Opa5 from "sap/ui/test/Opa5";
import opaTest from "sap/ui/test/opaQunit";
import Press from "sap/ui/test/actions/Press";

QUnit.module("DS4 Basis monitor");

opaTest("The application exposes the Basis monitoring tables", function () {
	const app = new Opa5();
	app.iStartMyUIComponent({ componentConfig: { name: "ds4.basis.monitor" } });
	for (const [tabId, tableIds] of [
		["infrastructureTab", ["hanaPeaks", "volumeIo"]],
		["workloadTab", ["abapWorkload", "jobs"]],
		["dataTab", ["hanaTables", "tableGrowth"]]
	] as const) {
		app.waitFor({
			id: tabId,
			viewName: "ds4.basis.monitor.view.Main",
			actions: new Press()
		});
		for (const id of tableIds) {
			app.waitFor({
				id,
				viewName: "ds4.basis.monitor.view.Main",
				success: () => Opa5.assert.ok(true, id + " is rendered"),
				errorMessage: id + " is missing"
			});
		}
	}
	app.iTeardownMyApp();
});
