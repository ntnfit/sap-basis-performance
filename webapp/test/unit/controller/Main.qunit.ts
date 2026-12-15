import Main from "ds4/basis/monitor/controller/Main.controller";

QUnit.module("Basis monitor refresh");

QUnit.test("Refresh handlers target their own tables", function (assert) {
	const refreshed: string[] = [];
	const controller = Object.create(Main.prototype) as Main;
	Object.defineProperty(controller, "byId", {
		value: (id: string) => ({
			getBinding: (aggregation: string) => ({
				refresh: () => refreshed.push(id + ":" + aggregation)
			})
		})
	});
	controller.onRefresh();
	controller.onRefreshPeaks();
	controller.onRefreshFootprints();
	controller.onRefreshIo();
	controller.onRefreshWorkload();
	controller.onRefreshGrowth();
	assert.deepEqual(refreshed, ["jobs:items", "hanaPeaks:items", "hanaTables:items", "volumeIo:items", "abapWorkload:items", "tableGrowth:items"]);
});

QUnit.test("Throughput uses MiB and seconds for OData Int64 values", function (assert) {
	assert.strictEqual(Main.prototype.formatThroughput("1048576", "1000000"), "1.00");
	assert.strictEqual(Main.prototype.formatThroughput("0", "1000000"), "0.00");
	assert.strictEqual(Main.prototype.formatThroughput("1048576", "0"), "—");
});
