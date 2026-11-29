///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct HandoffDossier {
  handoff_dossier_id : HandoffDossierId
  version_id : DatasetVersionId
  source_ready : Bool
  source_readiness_status : String
  source_validation_report_id : String
  source_validation_status : String
  source_validation_generated_at_ms : Int64
  source_validation_catalog_entry_count : Int32
  source_validation_covers_catalog : Bool
  source_validation_finding_count : Int32
  source_validation_blocker_count : Int32
  source_validation_warning_count : Int32
  source_repair_count : Int32
  source_repair_receipt_count : Int32
  source_repair_work_count : Int32
  source_repair_open_count : Int32
  source_repair_applied_count : Int32
  source_repair_applied_unvalidated_count : Int32
  source_repair_failed_count : Int32
  source_repair_pending_count : Int32
  output_refs : Array[DataRef]
  output_ref_count : Int32
  total_output_byte_count : Int64
  output_checksums : Array[String]
  ref_count : Int32
  refs : Array[MoonDataRef]
  validation_findings : Array[ValidationFinding]
  generated_at_ms : Int64
  summary : String
}

///|
pub fn handoff_dossier(
  handoff_dossier_id : HandoffDossierId,
  version_id : DatasetVersionId,
  source_ready : Bool,
  source_readiness_status : String,
  source_validation_report_id : String,
  source_validation_status : String,
  source_validation_generated_at_ms : Int64,
  source_validation_catalog_entry_count : Int32,
  source_validation_covers_catalog : Bool,
  source_validation_finding_count : Int32,
  source_validation_blocker_count : Int32,
  source_validation_warning_count : Int32,
  source_repair_count : Int32,
  source_repair_receipt_count : Int32,
  source_repair_work_count : Int32,
  source_repair_open_count : Int32,
  source_repair_applied_count : Int32,
  source_repair_applied_unvalidated_count : Int32,
  source_repair_failed_count : Int32,
  source_repair_pending_count : Int32,
  output_refs : Array[DataRef],
  refs : Array[MoonDataRef],
  validation_findings : Array[ValidationFinding],
  generated_at_ms : Int64,
  summary : String,
) -> HandoffDossier {
  {
    handoff_dossier_id,
    version_id,
    source_ready,
    source_readiness_status,
    source_validation_report_id,
    source_validation_status,
    source_validation_generated_at_ms,
    source_validation_catalog_entry_count,
    source_validation_covers_catalog,
    source_validation_finding_count,
    source_validation_blocker_count,
    source_validation_warning_count,
    source_repair_count,
    source_repair_receipt_count,
    source_repair_work_count,
    source_repair_open_count,
    source_repair_applied_count,
    source_repair_applied_unvalidated_count,
    source_repair_failed_count,
    source_repair_pending_count,
    output_refs,
    output_ref_count: output_refs.length(),
    total_output_byte_count: handoff_total_output_byte_count(output_refs),
    output_checksums: handoff_output_checksums(output_refs),
    ref_count: refs.length(),
    refs,
    validation_findings,
    generated_at_ms,
    summary,
  }
}

///|
fn handoff_total_output_byte_count(output_refs : Array[DataRef]) -> Int64 {
  let mut count = 0L
  for output in output_refs {
    count += output.byte_count
  }
  count
}

///|
fn push_unique_checksum(checksums : Array[String], checksum : String) -> Unit {
  if checksum == "" {
    return
  }
  for existing in checksums {
    if existing == checksum {
      return
    }
  }
  checksums.push(checksum)
}

///|
fn handoff_output_checksums(output_refs : Array[DataRef]) -> Array[String] {
  let checksums : Array[String] = []
  for output in output_refs {
    push_unique_checksum(checksums, output.checksum)
  }
  checksums
}
