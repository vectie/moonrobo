///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct MoonDataQualityGateView {
  quality_run_id : @moondata_core.QualityRunId
  status : String
  finding_count : Int32
  blocker_count : Int32
  warning_count : Int32
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct MoonDataExportView {
  export_manifest_id : @moondata_core.ExportManifestId
  target_format : String
  status : String
  output_refs : Array[@moondata_core.DataRef]
  report : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct MoonDataAnnotationView {
  annotation_set_id : @moondata_core.AnnotationSetId
  status : String
  reviewer : String
  created_at_ms : Int64
  labels : Array[@moondata_core.AnnotationLabel]
  target_refs : Array[@moondata_core.MoonDataRef]
  evidence_refs : Array[@moondata_core.MoonDataRef]
  summary : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct MoonDataReplayView {
  replay_artifact_id : @moondata_core.ReplayArtifactId
  viewer_profile : String
  created_at_ms : Int64
  episode_ids : Array[@moondata_core.EpisodeId]
  source_refs : Array[@moondata_core.MoonDataRef]
  generated_refs : Array[@moondata_core.DataRef]
  summary : String
}

///|
#derive(Debug, Eq, ToJson, FromJson)
pub(all) struct MoonDataDatasetSlice {
  root : String
  version_id : @moondata_core.DatasetVersionId
  dataset_id : @moondata_core.DatasetId
  status : String
  ready : Bool
  local_status : String
  validation_report_id : String
  validation_status : String
  catalog_generated_at_ms : Int64
  dataset_status : String
  accepted_episode_ids : Array[@moondata_core.EpisodeId]
  accepted_episode_count : Int32
  quality_gates : Array[MoonDataQualityGateView]
  exports : Array[MoonDataExportView]
  output_ref_count : Int32
  total_output_byte_count : Int64
  output_checksums : Array[String]
  annotations : Array[MoonDataAnnotationView]
  annotation_targets : Array[@moondata_core.AnnotationTargetIndex]
  annotation_target_count : Int32
  replays : Array[MoonDataReplayView]
  refs : Array[@moondata_core.MoonDataRef]
  summary : String
}

///|
fn quality_gate_view(
  quality : @moondata_core.QualityRun,
) -> MoonDataQualityGateView {
  {
    quality_run_id: quality.quality_run_id,
    status: quality.status,
    finding_count: quality.finding_count,
    blocker_count: quality.blocker_count,
    warning_count: quality.warning_count,
  }
}

///|
fn export_view(manifest : @moondata_core.ExportManifest) -> MoonDataExportView {
  {
    export_manifest_id: manifest.export_manifest_id,
    target_format: manifest.target_format,
    status: manifest.status,
    output_refs: manifest.output_refs,
    report: manifest.report,
  }
}

///|
fn slice_output_ref_count(exports : Array[MoonDataExportView]) -> Int32 {
  let mut count = 0
  for published in exports {
    count += published.output_refs.length()
  }
  count
}

///|
fn slice_total_output_byte_count(exports : Array[MoonDataExportView]) -> Int64 {
  let mut count = 0L
  for published in exports {
    for output in published.output_refs {
      count += output.byte_count
    }
  }
  count
}

///|
fn slice_output_checksums(exports : Array[MoonDataExportView]) -> Array[String] {
  let checksums : Array[String] = []
  for published in exports {
    for output in published.output_refs {
      push_unique_checksum(checksums, output.checksum)
    }
  }
  checksums
}

///|
fn annotation_view(
  set : @moondata_core.AnnotationSet,
) -> MoonDataAnnotationView {
  {
    annotation_set_id: set.annotation_set_id,
    status: set.status,
    reviewer: set.reviewer,
    created_at_ms: set.created_at_ms,
    labels: set.labels,
    target_refs: set.target_refs,
    evidence_refs: set.evidence_refs,
    summary: set.summary,
  }
}

///|
fn replay_view(artifact : @moondata_core.ReplayArtifact) -> MoonDataReplayView {
  {
    replay_artifact_id: artifact.replay_artifact_id,
    viewer_profile: artifact.viewer_profile,
    created_at_ms: artifact.created_at_ms,
    episode_ids: artifact.episode_ids,
    source_refs: artifact.source_refs,
    generated_refs: artifact.generated_refs,
    summary: artifact.summary,
  }
}

///|
fn all_quality_passed(gates : Array[MoonDataQualityGateView]) -> Bool {
  if gates.length() == 0 {
    return false
  }
  for gate in gates {
    if gate.status != "passed" || gate.blocker_count > 0 {
      return false
    }
  }
  true
}

///|
fn all_replays_materialized(replays : Array[MoonDataReplayView]) -> Bool {
  if replays.length() == 0 {
    return false
  }
  for replay in replays {
    if replay.generated_refs.length() == 0 {
      return false
    }
  }
  true
}

///|
fn slice_status(
  version : @moondata_core.DatasetVersion,
  gates : Array[MoonDataQualityGateView],
  exports : Array[MoonDataExportView],
  replays : Array[MoonDataReplayView],
) -> String {
  if version.status != "accepted" {
    "blocked"
  } else if !all_quality_passed(gates) {
    "blocked"
  } else if exports.length() == 0 {
    "pending-export"
  } else if !all_replays_materialized(replays) {
    "pending-replay"
  } else {
    "ready"
  }
}

///|
fn validated_slice_status(
  local_status : String,
  status : MoonDataStatus,
) -> String {
  if local_status != "ready" {
    local_status
  } else if status.ready {
    "ready"
  } else if status.latest_validation_status == "missing" {
    "missing-validation"
  } else {
    status.latest_validation_status
  }
}

///|
fn refs_for_slice(
  root : String,
  version : @moondata_core.DatasetVersion,
  gates : Array[MoonDataQualityGateView],
  exports : Array[MoonDataExportView],
  annotations : Array[MoonDataAnnotationView],
  annotation_targets : Array[@moondata_core.AnnotationTargetIndex],
  replays : Array[MoonDataReplayView],
) -> Array[@moondata_core.MoonDataRef] {
  let refs : Array[@moondata_core.MoonDataRef] = []
  refs.push(
    @moondata_core.moondata_ref(
      "dataset-version",
      version.version_id,
      @moondata_store.dataset_version_path(root, version.version_id),
      version.summary,
    ),
  )
  refs.push(
    @moondata_core.moondata_ref(
      "dataset",
      version.dataset_id,
      @moondata_store.dataset_kind_path(root, "curated", version.dataset_id),
      "curated dataset for slice \{version.version_id}",
    ),
  )
  for gate in gates {
    refs.push(
      @moondata_core.moondata_ref(
        "quality-run",
        gate.quality_run_id,
        @moondata_store.quality_run_path(root, gate.quality_run_id),
        "quality gate \{gate.status}",
      ),
    )
  }
  for published in exports {
    refs.push(
      @moondata_core.moondata_ref(
        "export-manifest",
        published.export_manifest_id,
        @moondata_store.export_manifest_path(root, published.export_manifest_id),
        published.report,
      ),
    )
  }
  for annotation in annotations {
    refs.push(
      @moondata_core.moondata_ref(
        "annotation-set",
        annotation.annotation_set_id,
        @moondata_store.annotation_set_path(root, annotation.annotation_set_id),
        annotation.summary,
      ),
    )
  }
  for target_index in annotation_targets {
    refs.push(
      @moondata_core.moondata_ref(
        "annotation-target-index",
        target_index.annotation_index_id,
        @moondata_store.annotation_target_index_path(
          root,
          target_index.annotation_index_id,
        ),
        target_index.summary,
      ),
    )
  }
  for replay in replays {
    refs.push(
      @moondata_core.moondata_ref(
        "replay-artifact",
        replay.replay_artifact_id,
        @moondata_store.replay_artifact_path(root, replay.replay_artifact_id),
        replay.summary,
      ),
    )
  }
  refs
}

///|
fn contains_id(ids : Array[String], id : String) -> Bool {
  for candidate in ids {
    if candidate == id {
      return true
    }
  }
  false
}

///|
fn slice_ref_ids(version : @moondata_core.DatasetVersion) -> Array[String] {
  let ids : Array[String] = [version.version_id, version.dataset_id]
  for episode_id in version.accepted_episode_ids {
    ids.push(episode_id)
  }
  ids
}

///|
fn refs_match_slice(
  refs : Array[@moondata_core.MoonDataRef],
  ids : Array[String],
) -> Bool {
  for moondata_ref in refs {
    if contains_id(ids, moondata_ref.artifact_id) {
      return true
    }
  }
  false
}

///|
fn matching_exports(
  root : String,
  catalog : @moondata_core.MoonDataCatalog,
  version_id : @moondata_core.DatasetVersionId,
) -> Result[Array[MoonDataExportView], @moondata_store.MoonDataStoreIssue] {
  let exports : Array[MoonDataExportView] = []
  for entry in catalog.entries {
    if entry.artifact_kind == "export-manifest" {
      let manifest = match
        @moondata_store.read_export_manifest(root, entry.artifact_id) {
        Ok(value) => value
        Err(error) => return Err(error)
      }
      if manifest.input_version_id == version_id {
        exports.push(export_view(manifest))
      }
    }
  }
  Ok(exports)
}

///|
fn matching_annotations(
  root : String,
  catalog : @moondata_core.MoonDataCatalog,
  version : @moondata_core.DatasetVersion,
) -> Result[Array[MoonDataAnnotationView], @moondata_store.MoonDataStoreIssue] {
  let ids = slice_ref_ids(version)
  let annotations : Array[MoonDataAnnotationView] = []
  for entry in catalog.entries {
    if entry.artifact_kind == "annotation-set" {
      let set = match
        @moondata_store.read_annotation_set(root, entry.artifact_id) {
        Ok(value) => value
        Err(error) => return Err(error)
      }
      if refs_match_slice(set.target_refs, ids) ||
        refs_match_slice(set.evidence_refs, ids) {
        annotations.push(annotation_view(set))
      }
    }
  }
  Ok(annotations)
}

///|
fn matching_annotation_targets(
  root : String,
  catalog : @moondata_core.MoonDataCatalog,
  version : @moondata_core.DatasetVersion,
) -> Result[
  Array[@moondata_core.AnnotationTargetIndex],
  @moondata_store.MoonDataStoreIssue,
] {
  let ids = slice_ref_ids(version)
  let indexes : Array[@moondata_core.AnnotationTargetIndex] = []
  for entry in catalog.entries {
    if entry.artifact_kind == "annotation-target-index" {
      let index = match
        @moondata_store.read_annotation_target_index(root, entry.artifact_id) {
        Ok(value) => value
        Err(error) => return Err(error)
      }
      if refs_match_slice(index.target_refs, ids) {
        indexes.push(index)
      }
    }
  }
  Ok(indexes)
}

///|
fn matching_replays(
  root : String,
  catalog : @moondata_core.MoonDataCatalog,
  version : @moondata_core.DatasetVersion,
) -> Result[Array[MoonDataReplayView], @moondata_store.MoonDataStoreIssue] {
  let ids = slice_ref_ids(version)
  let replays : Array[MoonDataReplayView] = []
  for entry in catalog.entries {
    if entry.artifact_kind == "replay-artifact" {
      let replay = match
        @moondata_store.read_replay_artifact(root, entry.artifact_id) {
        Ok(value) => value
        Err(error) => return Err(error)
      }
      if replay.dataset_id == version.dataset_id ||
        refs_match_slice(replay.source_refs, ids) ||
        replay.episode_ids.any(episode_id => contains_id(ids, episode_id)) {
        replays.push(replay_view(replay))
      }
    }
  }
  Ok(replays)
}

///|
pub fn read_dataset_slice(
  root : String,
  version_id : @moondata_core.DatasetVersionId,
) -> Result[MoonDataDatasetSlice, @moondata_store.MoonDataStoreIssue] {
  let version = match @moondata_store.read_dataset_version(root, version_id) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  let root_status = match read_status(root) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  let dataset = match
    @moondata_store.read_curated_dataset(root, version.dataset_id) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  let gates : Array[MoonDataQualityGateView] = []
  for quality_run_id in version.quality_run_ids {
    let quality = match @moondata_store.read_quality_run(root, quality_run_id) {
      Ok(value) => value
      Err(error) => return Err(error)
    }
    gates.push(quality_gate_view(quality))
  }
  let catalog = match @moondata_store.read_catalog(root) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  let exports = match matching_exports(root, catalog, version.version_id) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  let annotations = match matching_annotations(root, catalog, version) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  let annotation_targets = match
    matching_annotation_targets(root, catalog, version) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  let replays = match matching_replays(root, catalog, version) {
    Ok(value) => value
    Err(error) => return Err(error)
  }
  let output_count = slice_output_ref_count(exports)
  let output_byte_count = slice_total_output_byte_count(exports)
  let output_checksums = slice_output_checksums(exports)
  let local_status = slice_status(version, gates, exports, replays)
  let status = validated_slice_status(local_status, root_status)
  let refs = refs_for_slice(
    root, version, gates, exports, annotations, annotation_targets, replays,
  )
  Ok({
    root,
    version_id: version.version_id,
    dataset_id: version.dataset_id,
    status,
    ready: status == "ready",
    local_status,
    validation_report_id: root_status.latest_validation_report_id,
    validation_status: root_status.latest_validation_status,
    catalog_generated_at_ms: root_status.generated_at_ms,
    dataset_status: dataset.status,
    accepted_episode_ids: version.accepted_episode_ids,
    accepted_episode_count: version.accepted_episode_ids.length(),
    quality_gates: gates,
    exports,
    output_ref_count: output_count,
    total_output_byte_count: output_byte_count,
    output_checksums,
    annotations,
    annotation_targets,
    annotation_target_count: annotation_targets.length(),
    replays,
    refs,
    summary: "MoonData slice \{status}: version \{version.version_id}, local \{local_status}, validation \{root_status.latest_validation_status}, \{version.accepted_episode_ids.length()} accepted episode(s), \{exports.length()} export(s), \{output_count} output ref(s), \{output_byte_count} byte(s), \{annotations.length()} annotation(s), \{annotation_targets.length()} annotation target index(es), \{replays.length()} replay(s)",
  })
}
