-- Миграция существующей frac_core: суффикс _fk у всех внешних ключей
-- и увеличение точности числовых технологических/измеряемых значений.
-- Идемпотентна: повторно переименовывает только существующие старые имена.
-- На чистой установке DDL 03 уже создаёт новые имена; здесь выполнится только ALTER TYPE.

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well' AND column_name='oil_field_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well' AND column_name='oil_field_id_fk') THEN
    ALTER TABLE frac_core.well RENAME COLUMN oil_field_id TO oil_field_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='equipment_unit' AND column_name='equipment_type_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='equipment_unit' AND column_name='equipment_type_id_fk') THEN
    ALTER TABLE frac_core.equipment_unit RENAME COLUMN equipment_type_id TO equipment_type_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='fleet_unit_assignment' AND column_name='frac_fleet_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='fleet_unit_assignment' AND column_name='frac_fleet_id_fk') THEN
    ALTER TABLE frac_core.fleet_unit_assignment RENAME COLUMN frac_fleet_id TO frac_fleet_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='fleet_unit_assignment' AND column_name='equipment_unit_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='fleet_unit_assignment' AND column_name='equipment_unit_id_fk') THEN
    ALTER TABLE frac_core.fleet_unit_assignment RENAME COLUMN equipment_unit_id TO equipment_unit_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well_repair' AND column_name='well_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well_repair' AND column_name='well_id_fk') THEN
    ALTER TABLE frac_core.well_repair RENAME COLUMN well_id TO well_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well_repair' AND column_name='frac_fleet_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well_repair' AND column_name='frac_fleet_id_fk') THEN
    ALTER TABLE frac_core.well_repair RENAME COLUMN frac_fleet_id TO frac_fleet_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well_repair' AND column_name='crew_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well_repair' AND column_name='crew_id_fk') THEN
    ALTER TABLE frac_core.well_repair RENAME COLUMN crew_id TO crew_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well_repair' AND column_name='repair_type_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='well_repair' AND column_name='repair_type_id_fk') THEN
    ALTER TABLE frac_core.well_repair RENAME COLUMN repair_type_id TO repair_type_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='repair_stage' AND column_name='repair_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='repair_stage' AND column_name='repair_id_fk') THEN
    ALTER TABLE frac_core.repair_stage RENAME COLUMN repair_id TO repair_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='telemetry_measurement' AND column_name='repair_stage_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='telemetry_measurement' AND column_name='repair_stage_id_fk') THEN
    ALTER TABLE frac_core.telemetry_measurement RENAME COLUMN repair_stage_id TO repair_stage_id_fk;
  END IF;
  IF EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='equipment_maintenance' AND column_name='equipment_unit_id')
     AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema='frac_core' AND table_name='equipment_maintenance' AND column_name='equipment_unit_id_fk') THEN
    ALTER TABLE frac_core.equipment_maintenance RENAME COLUMN equipment_unit_id TO equipment_unit_id_fk;
  END IF;
END $$;

ALTER TABLE frac_core.well
  ALTER COLUMN design_depth_m TYPE NUMERIC(12,4);
ALTER TABLE frac_core.frac_fleet
  ALTER COLUMN max_operating_pressure_mpa TYPE NUMERIC(12,6);
ALTER TABLE frac_core.repair_type
  ALTER COLUMN planned_duration_hours TYPE NUMERIC(12,4);
ALTER TABLE frac_core.telemetry_measurement
  ALTER COLUMN pressure_mpa TYPE NUMERIC(14,6),
  ALTER COLUMN fluid_rate_m3_min TYPE NUMERIC(14,6),
  ALTER COLUMN proppant_concentration_kg_m3 TYPE NUMERIC(14,6),
  ALTER COLUMN cumulative_fluid_volume_m3 TYPE NUMERIC(18,6),
  ALTER COLUMN cumulative_proppant_mass_t TYPE NUMERIC(18,6);

COMMENT ON COLUMN frac_core.well.oil_field_id_fk IS 'FK на frac_core.oil_field(oil_field_id).';
COMMENT ON COLUMN frac_core.equipment_unit.equipment_type_id_fk IS 'FK на frac_core.equipment_type(equipment_type_id).';
COMMENT ON COLUMN frac_core.fleet_unit_assignment.frac_fleet_id_fk IS 'FK на frac_core.frac_fleet(frac_fleet_id).';
COMMENT ON COLUMN frac_core.fleet_unit_assignment.equipment_unit_id_fk IS 'FK на frac_core.equipment_unit(equipment_unit_id).';
COMMENT ON COLUMN frac_core.well_repair.well_id_fk IS 'FK на frac_core.well(well_id).';
COMMENT ON COLUMN frac_core.well_repair.frac_fleet_id_fk IS 'FK на frac_core.frac_fleet(frac_fleet_id).';
COMMENT ON COLUMN frac_core.well_repair.crew_id_fk IS 'FK на frac_core.crew(crew_id).';
COMMENT ON COLUMN frac_core.well_repair.repair_type_id_fk IS 'FK на frac_core.repair_type(repair_type_id).';
COMMENT ON COLUMN frac_core.repair_stage.repair_id_fk IS 'FK на frac_core.well_repair(repair_id).';
COMMENT ON COLUMN frac_core.telemetry_measurement.repair_stage_id_fk IS 'FK на frac_core.repair_stage(repair_stage_id).';
COMMENT ON COLUMN frac_core.equipment_maintenance.equipment_unit_id_fk IS 'FK на frac_core.equipment_unit(equipment_unit_id).';
