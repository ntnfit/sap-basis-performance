import BaseController from "./BaseController";
import Table from "sap/m/Table";
import Event from "sap/ui/base/Event";
import ODataListBinding from "sap/ui/model/odata/v4/ODataListBinding";
import ODataModel from "sap/ui/model/odata/v4/ODataModel";
import JSONModel from "sap/ui/model/json/JSONModel";

type Peak = { HostName: string; SampleHour: string; CpuPeak: string; DiskPeakBytes: string; DiskSizeBytes: string };
type Job = { JobName: string; RuntimeSeconds: string };
type Growth = { TableName: string; PeriodDays: number; GrowthBytes: string };
const bytesPerGigabyte = 1_000_000_000;
const gigabyteFormat = new Intl.NumberFormat(undefined, { maximumFractionDigits: 2 });

/**
 * @namespace ds4.basis.monitor.controller
 */
export default class Main extends BaseController {
	private readonly dashboard = new JSONModel({ section: "overview", busy: false, partial: false, jobs: [], tables: [] });

	public onInit(): void {
		this.getView().setModel(this.dashboard, "dashboard");
		void this.onRefreshOverview();
	}

	public onSectionChange(event: Event<{ key: string }>): void {
		this.dashboard.setProperty("/section", event.getParameter("key"));
	}

	public async onRefreshOverview(): Promise<void> {
		const model = this.getOwnerComponent()?.getModel();
		if (!(model instanceof ODataModel) || this.dashboard.getProperty("/busy")) {
			return;
		}
		this.dashboard.setProperty("/busy", true);
		const read = async <T>(path: string, limit: number): Promise<T[]> => {
			const binding = model.bindList(path);
			try {
				return (await binding.requestContexts(0, limit)).map(context => context.getObject() as T);
			} finally {
				binding.destroy();
			}
		};
		const [peaks, jobs, growth] = await Promise.allSettled([
			read<Peak>("/HostPeaks", 500),
			read<Job>("/BackgroundJobs", 5),
			read<Growth>("/TableGrowth", 5)
		]);
		const hostRows = peaks.status === "fulfilled" ? peaks.value : [];
		const ranking = [...hostRows].filter(row => row.CpuPeak != null)
			.sort((left, right) => Number(right.CpuPeak) - Number(left.CpuPeak));
		const disk = hostRows.reduce<number | undefined>((max, row) => {
			const capacity = Number(row.DiskSizeBytes);
			return capacity > 0 ? Math.max(max ?? 0, 100 * Number(row.DiskPeakBytes) / capacity) : max;
		}, undefined);
		const topJobs = jobs.status === "fulfilled" ? jobs.value : [];
		const topGrowth = growth.status === "fulfilled" ? growth.value : [];
		const format = new Intl.NumberFormat(undefined, { maximumFractionDigits: 1 });
		const rankBars = <T>(rows: T[], label: (row: T) => string, value: (row: T) => number, unit: string) => {
			const max = Math.max(1, ...rows.map(value));
			return rows.map(row => ({
				label: label(row),
				value: format.format(value(row)) + unit,
				percent: 100 * value(row) / max
			}));
		};
		this.dashboard.setData({
			section: String(this.dashboard.getProperty("/section")),
			busy: false,
			partial: [peaks, jobs, growth].some(result => result.status === "rejected"),
			metricsChecked: true,
			diskRisk: disk === undefined ? "Unverified" : disk >= 90 ? "Critical" : disk >= 80 ? "Watch" : "Below watch threshold",
			diskRiskState: disk === undefined ? "None" : disk >= 90 ? "Error" : disk >= 80 ? "Warning" : "Success",
			cpu: ranking[0] ? format.format(Number(ranking[0].CpuPeak)) + "%" : "—",
			disk: disk === undefined ? "—" : format.format(disk) + "%",
			job: topJobs[0] ? format.format(Number(topJobs[0].RuntimeSeconds) / 60) + " min" : "—",
			growth: topGrowth[0] ? this.formatGigabytes(topGrowth[0].GrowthBytes) + " GB" : "—",
			jobs: rankBars(topJobs, row => row.JobName, row => Number(row.RuntimeSeconds) / 60, " min"),
			tables: rankBars(topGrowth, row => row.TableName + " · " + row.PeriodDays + "d",
				row => Number(row.GrowthBytes) / bytesPerGigabyte, " GB")
		});
	}

	private showLoadError(tableId: string, event: Event<{ error?: Error }>, emptyText: string): void {
		(this.byId(tableId) as Table).setNoDataText(
			event.getParameter("error") ? "Unable to load data from DS4. Try Refresh." : emptyText
		);
	}

	public onRefresh(): void {
		(this.byId("jobs")?.getBinding("items") as ODataListBinding | undefined)?.refresh();
	}

	public onJobsRequested(): void {
		(this.byId("jobs") as Table).setBusy(true);
	}

	public onRefreshFootprints(): void {
		(this.byId("hanaTables")?.getBinding("items") as ODataListBinding | undefined)?.refresh();
	}

	public onRefreshPeaks(): void {
		(this.byId("hanaPeaks")?.getBinding("items") as ODataListBinding | undefined)?.refresh();
	}

	public onRefreshIo(): void {
		(this.byId("volumeIo")?.getBinding("items") as ODataListBinding | undefined)?.refresh();
	}

	public onRefreshWorkload(): void {
		(this.byId("abapWorkload")?.getBinding("items") as ODataListBinding | undefined)?.refresh();
	}

	public onRefreshGrowth(): void {
		(this.byId("tableGrowth")?.getBinding("items") as ODataListBinding | undefined)?.refresh();
	}

	public onGrowthReceived(event: Event<{ error?: Error }>): void {
		this.showLoadError("tableGrowth", event, "No data available.");
	}

	public onWorkloadReceived(event: Event<{ error?: Error }>): void {
		this.showLoadError("abapWorkload", event, "No data available.");
	}

	public onIoReceived(event: Event<{ error?: Error }>): void {
		this.showLoadError("volumeIo", event, "No data available.");
	}

	public formatGigabytes(bytes: string | number | null | undefined): string {
		if (bytes == null || bytes === "" || !Number.isFinite(Number(bytes))) {
			return "—";
		}
		return gigabyteFormat.format(Number(bytes) / bytesPerGigabyte);
	}

	public formatThroughput(bytes: string | number, microseconds: string | number): string {
		const size = Number(bytes);
		const duration = Number(microseconds);
		if (!Number.isFinite(size) || size < 0 || !Number.isFinite(duration) || duration <= 0) {
			return "—";
		}
		return (size / duration * 1_000_000 / 1_048_576).toFixed(2);
	}

	public onPeaksReceived(event: Event<{ error?: Error }>): void {
		this.showLoadError("hanaPeaks", event, "No data available.");
	}

	public onFootprintsReceived(event: Event<{ error?: Error }>): void {
		this.showLoadError("hanaTables", event, "No data available.");
	}

	public onJobsReceived(event: Event<{ error?: Error }>): void {
		(this.byId("jobs") as Table).setBusy(false);
		this.showLoadError("jobs", event, "No data available.");
	}
}
