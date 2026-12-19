-- Add optional location_id on bills so SA/Admin can bill on behalf of a specific shop/warehouse.
ALTER TABLE "sales_transactions" ADD COLUMN "location_id" BIGINT;
ALTER TABLE "service_bills" ADD COLUMN "location_id" BIGINT;
ALTER TABLE "battery_rents" ADD COLUMN "location_id" BIGINT;

CREATE INDEX "sales_transactions_location_id_idx" ON "sales_transactions"("location_id");
CREATE INDEX "service_bills_location_id_idx" ON "service_bills"("location_id");
CREATE INDEX "battery_rents_location_id_idx" ON "battery_rents"("location_id");

ALTER TABLE "sales_transactions"
  ADD CONSTRAINT "sales_transactions_location_id_fkey"
  FOREIGN KEY ("location_id") REFERENCES "locations"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "service_bills"
  ADD CONSTRAINT "service_bills_location_id_fkey"
  FOREIGN KEY ("location_id") REFERENCES "locations"("id") ON DELETE SET NULL ON UPDATE CASCADE;

ALTER TABLE "battery_rents"
  ADD CONSTRAINT "battery_rents_location_id_fkey"
  FOREIGN KEY ("location_id") REFERENCES "locations"("id") ON DELETE SET NULL ON UPDATE CASCADE;
