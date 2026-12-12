///|

///|
struct CommandResult {
  message : String
  dry_run_receipt_id : String
  approval_id : String
}

///|
struct ObservationRunResult {
  message : String
  session_id : String
  status : String
  frame_count : String
  latest_frame_id : String
  resident_availability : String
}

///|
struct TaskMessageResult {
  message : String
  task_id : String
  session_id : String
  classification : String
  next_route : String
  requires_review : String
  memory_path : String
  card_count : String
  resident_availability : String
  inline_conversation : TaskConversationResult?
  inline_loop_proof : PlatformLoopProofResult?
  inline_live_readiness : MoonroboLiveReadinessResult?
  inline_handoff : RoboHandoffResult?
}

///|
struct TaskMessageLedgerItem {
  task_id : String
  goal : String
  classification : String
  stage : String
  route : String
  next_route : String
  evaluated : String
  dry_run_collected : String
  approved : String
  executed : String
  requires_review : String
  physical_execution_allowed : String
  message_path : String
}

///|
struct TaskMessageLedgerResult {
  message : String
  message_count : String
  messages : Array[TaskMessageLedgerItem]
}

///|
struct TaskConversationTurn {
  turn_id : String
  task_id : String
  created_at_ms : String
  user_text : String
  robo_text : String
  classification : String
  stage : String
  next_route : String
  requires_review : String
  physical_execution_allowed : String
}

///|
struct TaskConversationResult {
  message : String
  turn_count : String
  latest_task_id : String
  turns : Array[TaskConversationTurn]
}

///|
struct ReviewedIntentDraft {
  intent_id : String
  robot_id : String
  capability : String
  parameters : Json
  requester : Json
  receipt_id : String
  now_ms : Json
  telemetry_age_ms : Json
  developer_gate : Json
}

///|
struct TaskMessageReviewResult {
  message : String
  task_id : String
  classification : String
  route : String
  reason : String
  physical_execution_allowed : String
  requires_review : String
  suggested_capability : String
  goal : String
  intent_draft : ReviewedIntentDraft?
}

///|
struct TaskMessageStatusResult {
  message : String
  task_id : String
  stage : String
  summary : String
  next_route : String
  runtime_status : String
  receipt_status : String
  bridge_status : String
  evaluated : String
  dry_run_collected : String
  approved : String
  executed : String
  runtime_required : String
}

///|
// Retain the complete decoded wire/state record, including regression-only metadata.
#warnings("-unused_field")
struct TaskLoopMappingResult {
  mapping_id : String
  robot_id : String
  resident_id : String
  bridge_id : String
  runtime_status : String
  availability : String
  mapped : String
  reachable : String
  latest_task_id : String
  latest_execution_status : String
  latest_feedback_status : String
  latest_command_outcome_status : String
  verified_execution_count : String
}

///|
// Retain the complete decoded wire/state record, including regression-only metadata.
#warnings("-unused_field")
struct TaskLoopExecutionProofResult {
  execution_count : String
  verified_count : String
  latest_snapshot_id : String
  latest_snapshot_path : String
  latest_status : String
  latest_verified : String
  latest_command_outcome_status : String
}

///|
// Retain the complete decoded wire/state record, including regression-only metadata.
#warnings("-unused_field")
struct TaskLoopSessionResult {
  session_id : String
  thread_id : String
  resident_id : String
  mapping_id : String
  robot_id : String
  bridge_id : String
  task_id : String
  latest_user_text : String
  latest_robo_text : String
  stage : String
  continuation_route : String
  dispatch_requested : String
  dispatch_ready : String
  execution_verified : String
  recovery_kind : String
  recovery_path : String
}

///|
struct RoboSessionResult {
  message : String
  status : String
  has_task_message : String
  loop_count : String
  turn_count : String
  session : TaskLoopSessionResult
  mapping : TaskLoopMappingResult
  execution_proof : TaskLoopExecutionProofResult
  handoff : RoboHandoffResult
}

///|
struct RoboHandoffResult {
  status : String
  can_act : String
  needs_operator : String
  needs_moonclaw : String
  accepts_task_messages : String
  physical_execution_allowed : String
  next_owner : String
  next_method : String
  next_route : String
  target_route : String
  next_kind : String
  next_title : String
  queue_count : String
  readiness_status : String
  loop_status : String
  loop_percent : String
}

///|
struct RoboTurnResult {
  message : String
  turn_id : String
  turn_path : String
  status : String
  accepted : String
  moonclaw_handoff : String
  task_id : String
  next_owner : String
  next_kind : String
  next_route : String
  can_act : String
  needs_moonclaw : String
}

///|
struct RoboLoopResult {
  message : String
  loop_id : String
  loop_path : String
  status : String
  accepted : String
  turn : RoboTurnResult?
  final_owner : String
  final_kind : String
  final_route : String
}

///|
struct RoboLoopHistoryResult {
  message : String
  loop_count : String
  loops : Array[RoboLoopResult]
}

///|
struct RoboTurnHistoryResult {
  message : String
  turn_count : String
  turns : Array[RoboTurnResult]
}

///|
struct TaskExecutionProofResult {
  message : String
  execution_count : String
  verified_count : String
  latest_snapshot_id : String
  latest_status : String
  latest_task_id : String
  latest_bridge_status : String
  latest_runtime_status : String
  latest_runtime_health_persisted : String
}

///|
struct PlatformLoopProofCheckResult {
  code : String
  label : String
  ready : String
  evidence_route : String
  evidence_path : String
  message : String
}

///|
struct PlatformLoopProofResult {
  message : String
  status : String
  ready : String
  completed_count : String
  total_count : String
  percent : String
  robot_id : String
  readiness_status : String
  readiness_pass_count : String
  readiness_fail_count : String
  latest_task_execution_path : String
  latest_gateway_command_path : String
  latest_robo_loop_path : String
  next_route : String
  checks : Array[PlatformLoopProofCheckResult]
  auto_feedback_attempted : String
  auto_feedback_status : String
  auto_feedback_message : String
}

///|
struct MoonroboLiveReadinessResult {
  message : String
  status : String
  ready_for_live_sdk : String
  can_run_proof_session : String
  can_submit_gateway_command : String
  physical_execution_allowed : String
  robot_id : String
  bridge_id : String
  runtime_status : String
  runtime_bridge_base_url : String
  runtime_health_path : String
  runtime_validation_session_path : String
  calibration_status : String
  calibration_path : String
  calibration_pending_revalidation : String
  proof_session_count : String
  latest_proof_session_path : String
  proof_session_feedback_binding_required_count : String
  proof_session_feedback_binding_success_count : String
  proof_session_feedback_closed : String
  proof_session_latest_feedback_status : String
  proof_session_latest_feedback_message : String
  next_method : String
  next_route : String
  next_title : String
}

///|
struct MoonDataArtifactResult {
  artifact_kind : String
  artifact_id : String
  manifest_path : String
  status : String
  summary : String
}

///|
// Retain the complete decoded wire/state record, including regression-only metadata.
#warnings("-unused_field")
struct MoonDataStatusResult {
  root : String
  catalog_path : String
  initialized : String
  status : String
  ready : String
  artifact_count : String
  dataset_count : String
  capture_count : String
  episode_count : String
  frame_count : String
  robot_model_count : String
  quality_count : String
  version_count : String
  replay_count : String
  export_count : String
  validation_status : String
  blocker_count : String
  warning_count : String
  repair_open_count : String
  artifacts : Array[MoonDataArtifactResult]
  message : String
}

///|
struct PlatformProofSessionResult {
  message : String
  session_id : String
  session_path : String
  persisted : String
  status : String
  ready : String
  attempted_count : String
  requested_iterations : String
  stop_reason : String
  latest_proof_path : String
  next_route : String
  auto_feedback_attempted_count : String
  auto_feedback_success_count : String
  latest_auto_feedback_status : String
  latest_auto_feedback_message : String
}

///|
struct PlatformProofSessionListResult {
  message : String
  session_count : String
  sessions : Array[PlatformProofSessionResult]
}

///|
struct MoonroboLiveExerciseResult {
  message : String
  exercise_id : String
  exercise_path : String
  persisted : String
  status : String
  command_status : String
  proof_session_id : String
  proof_status : String
  readiness_status : String
  memory_path : String
  next_route : String
}

///|
struct MoonroboLiveExerciseHistoryResult {
  message : String
  exercise_count : String
  exercises : Array[MoonroboLiveExerciseResult]
}

///|
struct MoonroboLiveClosureResult {
  message : String
  exercise_count : String
  has_exercise : String
  exercise_id : String
  exercise_path : String
  closed : String
  status : String
  missing_count : String
  missing : Array[String]
  next_route : String
}

///|
struct MoonClawContextResult {
  surface : String
  summary : String
  review_count : String
  needs_human_count : String
  latest_review_id : String
  latest_review_summary : String
  next_label : String
  next_route : String
}

///|
// Retain the complete decoded wire/state record, including regression-only metadata.
#warnings("-unused_field-struct_never_constructed")
struct MoonClawRoutineRunResult {
  message : String
  run_id : String
  status : String
  invoked : String
  record_path : String
  plan_status : String
  plan_owner : String
  step_count : String
  next_kind : String
  next_route : String
  error_code : String
  error_message : String
}

///|
#derive(FromJson, ToJson)
struct RuntimeSupervisorProcessSummary {
  process_id : String
  state : String
  command_available : Bool
}

///|
#derive(FromJson, ToJson)
struct RuntimeSupervisorIssueSummary {
  code : String
  path : String
  message : String
}

///|
#derive(FromJson, ToJson)
struct RuntimeSupervisorStatus {
  status : String
  ready : Bool
  snapshot_ready : Bool
  bridge_base_url : String
  processes : Array[RuntimeSupervisorProcessSummary]
  issues : Array[RuntimeSupervisorIssueSummary]
}

///|
struct RuntimeHealthResult {
  status : String
  persisted : String
  runtime_health_path : String
  latest_runtime_health_path : String
  telemetry_ok : String
  telemetry_status : String
  telemetry_message : String
  telemetry_frame_id : String
}

///|
struct RuntimeLogResult {
  active : String
  running : String
  status : String
  log_path : String
  exists : String
  truncated : String
  line_count : String
  max_lines : String
  tail : String
}

///|
struct RuntimeValidationResult {
  status : String
  ready_for_live_sdk : String
  persisted : String
  report_path : String
  latest_report_path : String
  calibration_path : String
  latest_calibration_path : String
  pass_count : String
  fail_count : String
  check_count : String
}

///|
struct RuntimeValidationSessionResult {
  message : String
  persisted : String
  sample_count : String
  session_path : String
  latest_session_path : String
  calibration_path : String
  latest_calibration_path : String
  status : String
  ready_for_live_sdk : String
  required_sample_count : String
  ready_sample_count : String
  blocked_sample_count : String
  first_blocker_code : String
  mapping_status : String
  mapping_stable : String
  mapping_matching_sample_count : String
  mapping_mismatch_sample_count : String
  mapping_message : String
  calibration_status : String
  calibration_action_count : String
  calibration_blocking_action_count : String
}

///|
struct RuntimeCalibrationActionResult {
  action_id : String
  blocker_code : String
  severity : String
  owner : String
  evidence_path : String
  summary : String
  next_step : String
}

///|
struct RuntimeCalibrationResult {
  message : String
  plan_id : String
  status : String
  runtime_id : String
  robot_id : String
  bridge_id : String
  action_count : String
  blocking_action_count : String
  actions : Array[RuntimeCalibrationActionResult]
}

///|
struct RuntimeCalibrationResolutionResult {
  message : String
  action_id : String
  blocker_code : String
  status : String
  resolution_path : String
  latest_resolution_path : String
  next_validation_route : String
}

///|
#derive(Debug, Eq, FromJson)
struct UrdfImportResult {
  imported : Bool
  activated : Bool
  source_path : String
  import_id : String
  import_root : String
  urdf_source_path : String
  urdf_path : String
  model_primary : String
  mesh_count : Int32
  copied_file_count : Int32
  joint_count : Int32
  link_count : Int32
  visual_count : Int32
  robot_name : String
  profile_path : String
  message : String
}

///|
#derive(Debug, Eq, FromJson)
struct UrdfEditorDocumentResult {
  model_primary : String
  model_path : String
  document : @urdf_editor.UrdfDocument
  components : Array[@urdf_editor.UrdfEditorComponentRow]
  session : @urdf_editor.UrdfEditorSession
}

///|
#derive(Debug, Eq, FromJson)
struct UrdfEditorEditReceiptResult {
  edit_id : String
  command : String
  target : String
  model_primary : String
  model_path : String
  changed : Bool
  status : String
  issue_count : Int32
  before_digest : String
  after_digest : String
  before_source_path : String
  after_source_path : String
  diff_summary : String
  receipt_path : String
}

///|
#derive(Debug, Eq, FromJson)
struct UrdfEditorHistoryResult {
  model_primary : String
  model_path : String
  receipt_count : Int32
  receipts : Array[UrdfEditorEditReceiptResult]
}

///|
#derive(Debug, Eq, FromJson)
struct UrdfEditorApplyResult {
  persisted : Bool
  model_primary : String
  model_path : String
  receipt_path : String
  edit : @urdf_editor.UrdfEditResult
  session : @urdf_editor.UrdfEditorSession
  receipt : UrdfEditorEditReceiptResult?
}

///|
#derive(Debug, Eq, FromJson)
struct UrdfEditorRevertResult {
  reverted : Bool
  model_primary : String
  model_path : String
  receipt_path : String
  source_path : String
  before_digest : String
  after_digest : String
  message : String
}

///|
#derive(Debug, Eq, ToJson)
struct UrdfEditorRestoreRequestBody {
  edit_id : String
  source_side : String
}

///|
#derive(Debug, Eq, ToJson)
struct UrdfEditorCompareRequestBody {
  edit_id : String
  compare_mode : String?
}

///|
#derive(Debug, Eq, FromJson)
struct UrdfEditorCompareResult {
  model_primary : String
  model_path : String
  receipt : UrdfEditorEditReceiptResult
  compare_mode : String
  left_label : String
  right_label : String
  left_source : String
  right_source : String
  before_document : @urdf_editor.UrdfDocument
  after_document : @urdf_editor.UrdfDocument
  diff : @urdf_editor.UrdfEditorSourceDiff
}

///|
#derive(Debug, Eq, ToJson)
struct UrdfEditorEditRequestBody {
  command : String
  joint_name : String?
  link_name : String?
  new_name : String?
  selected_node_id : String?
  session : @urdf_editor.UrdfEditorSession?
  material_node_id : String?
  visual_index : Int32?
  collision_index : Int32?
  origin : @urdf_editor.UrdfOriginPatch?
  axis : @urdf_editor.UrdfAxisPatch?
  limit : @urdf_editor.UrdfLimitPatch?
  dynamics : @urdf_editor.UrdfDynamicsPatch?
  mimic : @urdf_editor.UrdfMimicPatch?
  calibration : @urdf_editor.UrdfCalibrationPatch?
  safety_controller : @urdf_editor.UrdfSafetyControllerPatch?
  inertial : @urdf_editor.UrdfInertialPatch?
  material : @urdf_editor.UrdfMaterialPatch?
  geometry : @urdf_editor.UrdfGeometryPatch?
  extension : @urdf_editor.UrdfExtensionPatch?
  extension_attribute : @urdf_editor.UrdfExtensionAttributePatch?
  transmission : @urdf_editor.UrdfTransmissionPatch?
  gazebo_plugin : @urdf_editor.UrdfGazeboPluginPatch?
  link_create : @urdf_editor.UrdfLinkCreatePatch?
  joint_create : @urdf_editor.UrdfJointCreatePatch?
  visual_create : @urdf_editor.UrdfVisualCreatePatch?
  collision_create : @urdf_editor.UrdfCollisionCreatePatch?
  save : Bool
}

///|
#derive(Debug, Eq)
struct UrdfEditorTransformCommit {
  command : String
  selected_node_id : String
  link_name : String
  joint_name : String
  visual_index : String
  collision_index : String
  xyz : String
  rpy : String
}

///|
// Retain the complete decoded wire/state record, including regression-only metadata.
#warnings("-unused_field")
struct AppModel {
  snapshot : @cockpit.CockpitSnapshot
  robot_context : String
  active_view : String
  operate_section : String
  robot_section : String
  tasks_section : String
  data_section : String
  diagnostics_section : String
  source_url : String
  loading : Bool
  error : String?
  last_source : String
  moondata_url : String
  loading_moondata : Bool
  moondata_status : String
  latest_moondata : MoonDataStatusResult?
  moongate_url : String
  moongate_status : @moongate.MoonroboStatus
  runtime_supervisor_url : String
  runtime_supervisor_launch_url : String
  runtime_supervisor_start_url : String
  runtime_supervisor_stop_url : String
  runtime_emergency_stop_url : String
  runtime_health_url : String
  runtime_log_url : String
  runtime_validation_url : String
  runtime_validation_session_url : String
  runtime_calibration_resolution_url : String
  platform_readiness_url : String
  moonrobo_live_readiness_url : String
  platform_loop_proof_url : String
  platform_proof_session_url : String
  platform_proof_sessions_url : String
  live_closure_url : String
  live_exercises_url : String
  platform_prove_loop_url : String
  task_executions_url : String
  platform_bootstrap_url : String
  platform_runtime_proof_url : String
  urdf_import_url : String
  urdf_editor_document_url : String
  urdf_editor_history_url : String
  urdf_editor_edit_url : String
  urdf_editor_revert_url : String
  urdf_editor_restore_url : String
  urdf_editor_compare_url : String
  runtime_supervisor_status : RuntimeSupervisorStatus
  latest_runtime_health : RuntimeHealthResult?
  latest_runtime_log : RuntimeLogResult?
  latest_runtime_validation : RuntimeValidationResult?
  latest_runtime_validation_session : RuntimeValidationSessionResult?
  latest_runtime_calibration : RuntimeCalibrationResult?
  latest_runtime_calibration_resolution : RuntimeCalibrationResolutionResult?
  latest_platform_readiness : @readiness.PlatformReadinessReport?
  latest_platform_readiness_plan : @readiness.PlatformReadinessPlan?
  latest_moonrobo_live_readiness : MoonroboLiveReadinessResult?
  latest_platform_loop_proof : PlatformLoopProofResult?
  latest_platform_proof_session : PlatformProofSessionResult?
  latest_platform_proof_sessions : PlatformProofSessionListResult?
  latest_live_exercise : MoonroboLiveExerciseResult?
  latest_live_closure : MoonroboLiveClosureResult?
  latest_live_exercise_history : MoonroboLiveExerciseHistoryResult?
  latest_task_execution_proof : TaskExecutionProofResult?
  latest_urdf_import : UrdfImportResult?
  latest_urdf_editor_document : UrdfEditorDocumentResult?
  latest_urdf_editor_history : UrdfEditorHistoryResult?
  latest_urdf_editor_compare : UrdfEditorCompareResult?
  latest_urdf_editor_edit : UrdfEditorApplyResult?
  latest_urdf_editor_revert : UrdfEditorRevertResult?
  urdf_editor_session : @urdf_editor.UrdfEditorSession?
  platform_queue : @platform_queue.RobotPlatformQueue
  platform_queue_url : String
  intent_url : String
  dry_run_url : String
  approval_url : String
  execute_url : String
  task_message_url : String
  robo_session_url : String
  robo_loop_url : String
  robo_loops_url : String
  robo_turns_url : String
  task_message_ledger_url : String
  task_conversation_url : String
  observe_run_url : String
  moonclaw_context_url : String
  moonclaw_routine_run_url : String
  moonrobo_gateway_url : String
  evaluating : Bool
  collecting_dry_run : Bool
  approving : Bool
  executing : Bool
  submitting_task_message : Bool
  running_observation : Bool
  refreshing_moonclaw_context : Bool
  running_moonclaw_routine : Bool
  preparing_runtime_launch : Bool
  starting_runtime : Bool
  stopping_runtime : Bool
  stopping_emergency : Bool
  emergency_stop_status : String?
  validating_runtime_session : Bool
  resolving_runtime_calibration : Bool
  bootstrapping_platform : Bool
  proving_runtime : Bool
  proving_loop : Bool
  running_proof_session : Bool
  importing_urdf_model : Bool
  loading_urdf_editor_document : Bool
  loading_urdf_editor_history : Bool
  loading_urdf_editor_compare : Bool
  submitting_urdf_editor_edit : Bool
  reverting_urdf_editor_edit : Bool
  resolving_review : Bool
  loading_task_message_review : Bool
  loading_task_messages : Bool
  loading_task_conversation : Bool
  intent_status : String
  observation_status : String
  task_message_status : String
  task_message_ledger_status : String
  task_conversation_status : String
  task_message_review_status : String
  robo_session_status : String
  robo_loop_history_status : String
  robo_turn_history_status : String
  moonclaw_context_status : String
  moonclaw_routine_status : String
  runtime_launch_status : String
  runtime_health_status : String
  runtime_log_status : String
  runtime_validation_status : String
  runtime_validation_session_status : String
  runtime_calibration_status : String
  platform_readiness_status : String
  moonrobo_live_readiness_status : String
  platform_loop_proof_status : String
  platform_proof_session_status : String
  platform_proof_sessions_status : String
  live_exercise_status : String
  live_closure_status : String
  live_exercise_history_status : String
  platform_queue_status : String
  urdf_import_status : String
  urdf_editor_status : String
  walk_x : String
  walk_yaw : String
  walk_duration_ms : String
  task_message : String
  observation_task_id : String
  observation_frame_count : String
  dry_run_receipt_id : String
  approval_id : String
  command_revision : Int32
  walk_evaluated : Bool
  walk_executed : Bool
  latest_observation_run : ObservationRunResult?
  latest_task_message : TaskMessageResult?
  latest_task_message_ledger : TaskMessageLedgerResult?
  latest_task_conversation : TaskConversationResult?
  latest_task_message_review : TaskMessageReviewResult?
  latest_task_message_status : TaskMessageStatusResult?
  latest_robo_session : RoboSessionResult?
  latest_robo_loop : RoboLoopResult?
  latest_robo_turn : RoboTurnResult?
  latest_robo_loop_history : RoboLoopHistoryResult?
  latest_robo_turn_history : RoboTurnHistoryResult?
  active_reviewed_intent : ReviewedIntentDraft?
  pending_task_message_task_id : String
  pending_task_message_stage : String
  focused_task_message_task_id : String
  latest_moonclaw_context : MoonClawContextResult?
  latest_moonclaw_routine_run : MoonClawRoutineRunResult?
  urdf_import_source : String
  urdf_editor_command : String
  urdf_editor_joint_name : String
  urdf_editor_joint_type : String
  urdf_editor_link_name : String
  urdf_editor_child_link_name : String
  urdf_editor_new_name : String
  urdf_editor_visual_index : String
  urdf_editor_collision_index : String
  urdf_editor_xyz : String
  urdf_editor_rpy : String
  urdf_editor_axis_xyz : String
  urdf_editor_limit_lower : String
  urdf_editor_limit_upper : String
  urdf_editor_limit_effort : String
  urdf_editor_limit_velocity : String
  urdf_editor_dynamics_damping : String
  urdf_editor_dynamics_friction : String
  urdf_editor_mimic_joint : String
  urdf_editor_mimic_multiplier : String
  urdf_editor_mimic_offset : String
  urdf_editor_calibration_rising : String
  urdf_editor_calibration_falling : String
  urdf_editor_safety_soft_lower : String
  urdf_editor_safety_soft_upper : String
  urdf_editor_safety_k_position : String
  urdf_editor_safety_k_velocity : String
  urdf_editor_inertial_mass : String
  urdf_editor_inertial_ixx : String
  urdf_editor_inertial_ixy : String
  urdf_editor_inertial_ixz : String
  urdf_editor_inertial_iyy : String
  urdf_editor_inertial_iyz : String
  urdf_editor_inertial_izz : String
  urdf_editor_material_color_rgba : String
  urdf_editor_material_texture : String
  urdf_editor_geometry_kind : String
  urdf_editor_mesh_filename : String
  urdf_editor_mesh_scale : String
  urdf_editor_geometry_size : String
  urdf_editor_geometry_radius : String
  urdf_editor_geometry_length : String
  urdf_editor_extension_raw_source : String
  urdf_editor_extension_attr_name : String
  urdf_editor_extension_attr_value : String
  urdf_editor_transmission_type : String
  urdf_editor_transmission_joint : String
  urdf_editor_transmission_actuator : String
  urdf_editor_transmission_mechanical_reduction : String
  urdf_editor_plugin_name : String
  urdf_editor_plugin_filename : String
  urdf_editor_plugin_parameter_name : String
  urdf_editor_plugin_parameter_value : String
  urdf_editor_plugin_parameters : Array[UrdfEditorPluginParameterForm]
  urdf_editor_selected_node_id : String
}

///|
// Legacy routine callbacks remain regression-covered; no execution action is exposed.
#warnings("-unused_constructor")
enum Msg {
  SelectRobotContext(String)
  OpenRobotReplay
  OpenInspection(String)
  SelectCockpitView(String)
  SelectCockpitSection(String)
  RefreshSnapshot
  SnapshotLoaded(Result[@cockpit.CockpitSnapshot, String])
  RefreshMoonData
  MoonDataLoaded(Result[MoonDataStatusResult, String])
  RuntimeSupervisorLoaded(Result[RuntimeSupervisorStatus, String])
  PollRuntimeHealth
  RuntimeHealthLoaded(Result[RuntimeHealthResult, String])
  RuntimeLogLoaded(Result[RuntimeLogResult, String])
  RuntimeValidationLoaded(Result[RuntimeValidationResult, String])
  ValidateRuntimeSession
  RuntimeValidationSessionLoaded(Result[RuntimeValidationSessionResult, String])
  RuntimeCalibrationLoaded(Result[RuntimeCalibrationResult, String])
  ResolveRuntimeCalibration
  RuntimeCalibrationResolved(Result[RuntimeCalibrationResolutionResult, String])
  PlatformReadinessLoaded(Result[PlatformReadinessResult, String])
  MoonroboLiveReadinessLoaded(Result[MoonroboLiveReadinessResult, String])
  PlatformLoopProofLoaded(Result[PlatformLoopProofResult, String])
  ProofSessionsLoaded(Result[PlatformProofSessionListResult, String])
  RunProofSession
  ProofSessionRan(Result[PlatformProofSessionResult, String])
  LiveClosureLoaded(Result[MoonroboLiveClosureResult, String])
  LiveExercisesLoaded(Result[MoonroboLiveExerciseHistoryResult, String])
  ProveLoop
  LoopProven(Result[PlatformLoopProofResult, String])
  TaskExecutionProofLoaded(Result[TaskExecutionProofResult, String])
  BootstrapPlatform
  PlatformBootstrapped(Result[CommandResult, String])
  ProveRuntime
  RuntimeProven(Result[CommandResult, String])
  ImportUrdfModel
  UrdfModelImported(Result[UrdfImportResult, String])
  RefreshUrdfEditorDocument
  UrdfEditorDocumentLoaded(Result[UrdfEditorDocumentResult, String])
  RefreshUrdfEditorHistory
  UrdfEditorHistoryLoaded(Result[UrdfEditorHistoryResult, String])
  CompareUrdfEditorReceipt(String, String)
  UrdfEditorCompareLoaded(Result[UrdfEditorCompareResult, String])
  PreviewUrdfEditorEdit
  SaveUrdfEditorEdit
  SaveUrdfEditorSession
  UndoUrdfEditorSession
  RedoUrdfEditorSession
  UrdfEditorEditSubmitted(Result[UrdfEditorApplyResult, String])
  RevertUrdfEditorEdit
  RestoreUrdfEditorReceipt(String, String)
  UrdfEditorEditReverted(Result[UrdfEditorRevertResult, String])
  PrepareRuntimeLaunch
  RuntimeLaunchPrepared(Result[CommandResult, String])
  StartRuntime
  RuntimeStarted(Result[CommandResult, String])
  StopRuntime
  RuntimeStopped(Result[CommandResult, String])
  EmergencyStopRuntime
  RuntimeEmergencyStopped(Result[CommandResult, String])
  MoonGateLoaded(Result[@moongate.MoonroboStatus, String])
  WorkQueueLoaded(Result[@platform_queue.RobotPlatformQueue, String])
  OpenTaskMessageReview
  OpenTaskMessageReviewRoute(String)
  ContinueTaskMessage(String, String)
  TaskMessageReviewLoaded(Result[TaskMessageReviewResult, String])
  TaskStepChecked(Result[TaskMessageStatusResult, String])
  TaskMessageStatusLoaded(Result[TaskMessageStatusResult, String])
  EvaluateReviewedIntent
  EvaluateWalk
  IntentEvaluated(Result[CommandResult, String])
  CollectDryRun
  DryRunCollected(Result[CommandResult, String])
  ApproveWalk
  ApprovalRecorded(Result[CommandResult, String])
  ExecuteWalk
  CommandReply(Int32, Msg)
  ExecutionRecorded(Result[CommandResult, String])
  SubmitTaskMessage
  TaskMessageSubmitted(Result[TaskMessageResult, String])
  RunTaskLoop
  RoboSessionLoaded(Result[RoboSessionResult, String])
  RoboLoopRan(Result[RoboLoopResult, String])
  RoboLoopHistoryLoaded(Result[RoboLoopHistoryResult, String])
  RoboTurnHistoryLoaded(Result[RoboTurnHistoryResult, String])
  RefreshTaskMessages
  TaskMessagesLoaded(Result[TaskMessageLedgerResult, String])
  TaskConversationLoaded(Result[TaskConversationResult, String])
  RunObservation
  ObservationRunCompleted(Result[ObservationRunResult, String])
  RefreshMoonClawContext
  MoonClawContextLoaded(Result[MoonClawContextResult, String])
  RunMoonClawRoutine
  MoonClawRoutineRan(Result[MoonClawRoutineRunResult, String])
  AcceptLatestReview
  ReviewAccepted(Result[CommandResult, String])
  UpdateWalkX(String)
  UpdateWalkYaw(String)
  UpdateWalkDuration(String)
  UpdateTaskMessage(String)
  UpdateObservationTaskId(String)
  UpdateObservationFrameCount(String)
  UpdateUrdfImportSource(String)
  UpdateUrdfEditorCommand(String)
  UpdateUrdfEditorJointName(String)
  UpdateUrdfEditorJointType(String)
  UpdateUrdfEditorLinkName(String)
  UpdateUrdfEditorChildLinkName(String)
  UpdateUrdfEditorNewName(String)
  UpdateUrdfEditorVisualIndex(String)
  UpdateUrdfEditorCollisionIndex(String)
  UpdateUrdfEditorXyz(String)
  UpdateUrdfEditorRpy(String)
  UpdateUrdfEditorAxisXyz(String)
  UpdateUrdfEditorLimitLower(String)
  UpdateUrdfEditorLimitUpper(String)
  UpdateUrdfEditorLimitEffort(String)
  UpdateUrdfEditorLimitVelocity(String)
  UpdateUrdfEditorDynamicsDamping(String)
  UpdateUrdfEditorDynamicsFriction(String)
  UpdateUrdfEditorMimicJoint(String)
  UpdateUrdfEditorMimicMultiplier(String)
  UpdateUrdfEditorMimicOffset(String)
  UpdateUrdfEditorCalibrationRising(String)
  UpdateUrdfEditorCalibrationFalling(String)
  UpdateUrdfEditorSafetySoftLower(String)
  UpdateUrdfEditorSafetySoftUpper(String)
  UpdateUrdfEditorSafetyKPosition(String)
  UpdateUrdfEditorSafetyKVelocity(String)
  UpdateUrdfEditorInertialMass(String)
  UpdateUrdfEditorInertialIxx(String)
  UpdateUrdfEditorInertialIxy(String)
  UpdateUrdfEditorInertialIxz(String)
  UpdateUrdfEditorInertialIyy(String)
  UpdateUrdfEditorInertialIyz(String)
  UpdateUrdfEditorInertialIzz(String)
  UpdateUrdfEditorMaterialColorRgba(String)
  UpdateUrdfEditorMaterialTexture(String)
  UpdateUrdfEditorGeometryKind(String)
  UpdateUrdfEditorMeshFilename(String)
  UpdateUrdfEditorMeshScale(String)
  UpdateUrdfEditorGeometrySize(String)
  UpdateUrdfEditorGeometryRadius(String)
  UpdateUrdfEditorGeometryLength(String)
  UpdateUrdfEditorExtensionRawSource(String)
  UpdateUrdfEditorExtensionAttrName(String)
  UpdateUrdfEditorExtensionAttrValue(String)
  UpdateUrdfEditorTransmissionType(String)
  UpdateUrdfEditorTransmissionJoint(String)
  UpdateUrdfEditorTransmissionActuator(String)
  UpdateUrdfEditorTransmissionMechanicalReduction(String)
  UpdateUrdfEditorPluginName(String)
  UpdateUrdfEditorPluginFilename(String)
  UpdateUrdfEditorPluginParameterName(String)
  UpdateUrdfEditorPluginParameterValue(String)
  UpdateUrdfEditorPluginParameterNameAt(Int32, String)
  UpdateUrdfEditorPluginParameterValueAt(Int32, String)
  AddUrdfEditorPluginParameter
  AddUrdfEditorPluginSchemaParameter(String)
  RemoveUrdfEditorPluginParameter(Int32)
  ApplyUrdfEditorPluginSchema(String)
  SelectUrdfEditorNode(String)
  UrdfEditorTransformCommitted(UrdfEditorTransformCommit)
}

///|
fn default_snapshot_url() -> String {
  "/api/cockpit/snapshot"
}

///|
fn default_moondata_url() -> String {
  "/api/moondata/status"
}

///|
fn default_intent_url() -> String {
  "/api/intents/evaluate"
}

///|
fn default_dry_run_url() -> String {
  "/api/intents/dry-run"
}

///|
fn default_approval_url() -> String {
  "/api/intents/approve"
}

///|
fn default_execute_url() -> String {
  "/api/intents/execute"
}

///|
fn default_task_message_url() -> String {
  "/api/moonrobo/ask"
}

///|
fn default_robo_session_url() -> String {
  "/api/moonrobo/session"
}

///|
fn default_robo_loop_url() -> String {
  "/api/moonrobo/loop"
}

///|
fn default_robo_turns_url() -> String {
  "/api/moonrobo/turns"
}

///|
fn default_robo_loops_url() -> String {
  "/api/moonrobo/loops"
}

///|
fn default_task_message_ledger_url() -> String {
  "/api/moonbook/task-messages"
}

///|
fn default_task_conversation_url() -> String {
  "/api/moonbook/conversation"
}

///|
fn default_observe_run_url() -> String {
  "/api/moontown/tasks/observe-run"
}

///|
fn default_moonclaw_context_url() -> String {
  "/api/moonclaw/context"
}

///|
fn default_moonclaw_routine_run_url() -> String {
  ""
}

///|
fn default_moonrobo_gateway_url() -> String {
  browser_moonrobo_gateway_url()
}

///|
#cfg(target="js")
extern "js" fn browser_moonrobo_gateway_url() -> String =
  #| () => {
  #|   const configured = globalThis.__MOONROBO_HOST_URL;
  #|   if (typeof configured === "string" && configured.trim()) {
  #|     return configured.trim().replace(/\/+$/, "");
  #|   }
  #|   if (globalThis.location?.origin) {
  #|     return globalThis.location.origin.replace(/\/+$/, "");
  #|   }
  #|   return "http://127.0.0.1:5290";
  #| }

///|
#cfg(not(target="js"))
fn browser_moonrobo_gateway_url() -> String {
  "http://127.0.0.1:5290"
}

///|
fn default_moongate_url() -> String {
  "/api/moongate/status"
}

///|
fn default_runtime_supervisor_url() -> String {
  "/api/runtime/supervisor"
}

///|
fn default_runtime_supervisor_launch_url() -> String {
  "/api/runtime/supervisor/launch"
}

///|
fn default_runtime_supervisor_start_url() -> String {
  "/api/runtime/supervisor/start"
}

///|
fn default_runtime_supervisor_stop_url() -> String {
  "/api/runtime/supervisor/stop"
}

///|
fn default_runtime_emergency_stop_url() -> String {
  "/api/runtime/emergency-stop"
}

///|
fn default_runtime_health_url() -> String {
  "/api/runtime/health"
}

///|
fn default_runtime_log_url() -> String {
  "/api/runtime/log"
}

///|
fn default_runtime_validation_url() -> String {
  "/api/runtime/validation"
}

///|
fn default_runtime_validation_session_url() -> String {
  "/api/runtime/validation/session"
}

///|
fn default_runtime_calibration_resolution_url() -> String {
  "/api/moonclaw/runtime-calibration/resolve"
}

///|
fn default_platform_readiness_url() -> String {
  "/api/moonrobo/readiness"
}

///|
fn default_moonrobo_live_readiness_url() -> String {
  "/api/moonrobo/live-readiness"
}

///|
fn default_platform_loop_proof_url() -> String {
  "/api/moonrobo/loop-proof"
}

///|
fn default_platform_proof_session_url() -> String {
  "/api/moonrobo/proof-session"
}

///|
fn default_platform_proof_sessions_url() -> String {
  "/api/moonrobo/proof-sessions"
}

///|
fn default_live_closure_url() -> String {
  "/api/moonrobo/live-closure"
}

///|
fn default_live_exercises_url() -> String {
  "/api/moonrobo/live-exercises"
}

///|
fn default_platform_prove_loop_url() -> String {
  "/api/moonrobo/prove-loop"
}

///|
fn default_task_executions_url() -> String {
  "/api/moonrobo/executions"
}

///|
fn default_platform_bootstrap_url() -> String {
  "/api/moonrobo/bootstrap"
}

///|
fn default_platform_runtime_proof_url() -> String {
  "/api/moonrobo/runtime-proof"
}

///|
fn runtime_health_poll_interval_ms() -> Int32 {
  5000
}

///|
#cfg(target="js")
fn schedule_runtime_health_poll(
  dispatch : (Msg) -> @rabbita.Cmd,
) -> @rabbita.Cmd {
  @rabbita.delay(dispatch(PollRuntimeHealth), runtime_health_poll_interval_ms())
}

///|
#cfg(not(target="js"))
fn schedule_runtime_health_poll(
  _dispatch : (Msg) -> @rabbita.Cmd,
) -> @rabbita.Cmd {
  @rabbita.none
}

///|
fn default_platform_queue_url() -> String {
  "/api/moonrobo/platform-queue"
}

///|
fn default_urdf_import_url() -> String {
  "/api/robobook/import-urdf"
}

///|
fn default_urdf_editor_document_url() -> String {
  "/api/robobook/urdf/document"
}

///|
fn default_urdf_editor_history_url() -> String {
  "/api/robobook/urdf/history"
}

///|
fn default_urdf_editor_edit_url() -> String {
  "/api/robobook/urdf/edit"
}

///|
fn default_urdf_editor_revert_url() -> String {
  "/api/robobook/urdf/revert"
}

///|
fn default_urdf_editor_restore_url() -> String {
  "/api/robobook/urdf/restore"
}

///|
fn default_urdf_editor_compare_url() -> String {
  "/api/robobook/urdf/compare"
}

///|
fn default_urdf_import_source() -> String {
  "examples/noetix-e1/e1_asm_251028"
}

///|
fn init_model() -> AppModel {
  {
    snapshot: sample_snapshot(),
    robot_context: initial_robot_context(),
    active_view: "operate",
    operate_section: "control",
    robot_section: "model",
    tasks_section: "chat",
    data_section: "experiments",
    diagnostics_section: "connection",
    source_url: default_snapshot_url(),
    loading: true,
    error: None,
    last_source: "sample fallback",
    moondata_url: default_moondata_url(),
    loading_moondata: true,
    moondata_status: "Loading MoonData status",
    latest_moondata: None,
    moongate_url: default_moongate_url(),
    moongate_status: sample_moongate_status(),
    runtime_supervisor_url: default_runtime_supervisor_url(),
    runtime_supervisor_launch_url: default_runtime_supervisor_launch_url(),
    runtime_supervisor_start_url: default_runtime_supervisor_start_url(),
    runtime_supervisor_stop_url: default_runtime_supervisor_stop_url(),
    runtime_emergency_stop_url: default_runtime_emergency_stop_url(),
    runtime_health_url: default_runtime_health_url(),
    runtime_log_url: default_runtime_log_url(),
    runtime_validation_url: default_runtime_validation_url(),
    runtime_validation_session_url: default_runtime_validation_session_url(),
    runtime_calibration_resolution_url: default_runtime_calibration_resolution_url(),
    platform_readiness_url: default_platform_readiness_url(),
    moonrobo_live_readiness_url: default_moonrobo_live_readiness_url(),
    platform_loop_proof_url: default_platform_loop_proof_url(),
    platform_proof_session_url: default_platform_proof_session_url(),
    platform_proof_sessions_url: default_platform_proof_sessions_url(),
    live_closure_url: default_live_closure_url(),
    live_exercises_url: default_live_exercises_url(),
    platform_prove_loop_url: default_platform_prove_loop_url(),
    task_executions_url: default_task_executions_url(),
    platform_bootstrap_url: default_platform_bootstrap_url(),
    platform_runtime_proof_url: default_platform_runtime_proof_url(),
    urdf_import_url: default_urdf_import_url(),
    urdf_editor_document_url: default_urdf_editor_document_url(),
    urdf_editor_history_url: default_urdf_editor_history_url(),
    urdf_editor_edit_url: default_urdf_editor_edit_url(),
    urdf_editor_revert_url: default_urdf_editor_revert_url(),
    urdf_editor_restore_url: default_urdf_editor_restore_url(),
    urdf_editor_compare_url: default_urdf_editor_compare_url(),
    runtime_supervisor_status: sample_runtime_supervisor_status(),
    latest_runtime_health: None,
    latest_runtime_log: None,
    latest_runtime_validation: None,
    latest_runtime_validation_session: None,
    latest_runtime_calibration: None,
    latest_runtime_calibration_resolution: None,
    latest_platform_readiness: None,
    latest_platform_readiness_plan: None,
    latest_moonrobo_live_readiness: None,
    latest_platform_loop_proof: None,
    latest_platform_proof_session: None,
    latest_platform_proof_sessions: None,
    latest_live_exercise: None,
    latest_live_closure: None,
    latest_live_exercise_history: None,
    latest_task_execution_proof: None,
    latest_urdf_import: None,
    latest_urdf_editor_document: None,
    latest_urdf_editor_history: None,
    latest_urdf_editor_compare: None,
    latest_urdf_editor_edit: None,
    latest_urdf_editor_revert: None,
    urdf_editor_session: None,
    platform_queue: sample_platform_queue(),
    platform_queue_url: default_platform_queue_url(),
    intent_url: default_intent_url(),
    dry_run_url: default_dry_run_url(),
    approval_url: default_approval_url(),
    execute_url: default_execute_url(),
    task_message_url: default_task_message_url(),
    robo_session_url: default_robo_session_url(),
    robo_loop_url: default_robo_loop_url(),
    robo_loops_url: default_robo_loops_url(),
    robo_turns_url: default_robo_turns_url(),
    task_message_ledger_url: default_task_message_ledger_url(),
    task_conversation_url: default_task_conversation_url(),
    observe_run_url: default_observe_run_url(),
    moonclaw_context_url: default_moonclaw_context_url(),
    moonclaw_routine_run_url: default_moonclaw_routine_run_url(),
    moonrobo_gateway_url: default_moonrobo_gateway_url(),
    evaluating: false,
    collecting_dry_run: false,
    approving: false,
    executing: false,
    submitting_task_message: false,
    running_observation: false,
    refreshing_moonclaw_context: false,
    running_moonclaw_routine: false,
    preparing_runtime_launch: false,
    starting_runtime: false,
    stopping_runtime: false,
    stopping_emergency: false,
    emergency_stop_status: None,
    validating_runtime_session: false,
    resolving_runtime_calibration: false,
    bootstrapping_platform: false,
    proving_runtime: false,
    proving_loop: false,
    running_proof_session: false,
    importing_urdf_model: false,
    loading_urdf_editor_document: false,
    loading_urdf_editor_history: false,
    loading_urdf_editor_compare: false,
    submitting_urdf_editor_edit: false,
    reverting_urdf_editor_edit: false,
    resolving_review: false,
    loading_task_message_review: false,
    loading_task_messages: false,
    loading_task_conversation: false,
    intent_status: "No command submitted",
    observation_status: "No observation run submitted",
    task_message_status: "No task message submitted",
    task_message_ledger_status: "No task-message ledger loaded",
    task_conversation_status: "No Robo conversation loaded",
    task_message_review_status: "No task-message review loaded",
    robo_session_status: "No Robo session loaded",
    robo_loop_history_status: "No Robo loop history loaded",
    robo_turn_history_status: "No Robo turn history loaded",
    moonclaw_context_status: "No MoonClaw context loaded",
    moonclaw_routine_status: "Agent work uses the installed MoonRobo adapter in MoonDesk / MoonFlow",
    runtime_launch_status: "Runtime launch not prepared",
    runtime_health_status: "Runtime health not polled",
    runtime_log_status: "Runtime log not polled",
    runtime_validation_status: "Runtime validation not polled",
    runtime_validation_session_status: "Runtime validation session not run",
    runtime_calibration_status: "Runtime calibration not loaded",
    platform_readiness_status: "Platform readiness not loaded",
    moonrobo_live_readiness_status: "Live readiness not loaded",
    platform_loop_proof_status: "Loop proof not loaded",
    platform_proof_session_status: "Proof session not run",
    platform_proof_sessions_status: "Proof-session history not loaded",
    live_exercise_status: "Live-exercise history not loaded",
    live_closure_status: "Live closure not loaded",
    live_exercise_history_status: "Live-exercise history not loaded",
    platform_queue_status: "Sample queue loaded",
    urdf_import_status: "No URDF import submitted",
    urdf_editor_status: "No URDF document loaded",
    walk_x: "0.10",
    walk_yaw: "0.00",
    walk_duration_ms: "1000",
    task_message: "inspect robot status",
    observation_task_id: "standing-goal-cockpit",
    observation_frame_count: "3",
    dry_run_receipt_id: "",
    approval_id: "",
    command_revision: 0,
    walk_evaluated: false,
    walk_executed: false,
    latest_observation_run: None,
    latest_task_message: None,
    latest_task_message_ledger: None,
    latest_task_conversation: None,
    latest_task_message_review: None,
    latest_task_message_status: None,
    latest_robo_session: None,
    latest_robo_loop: None,
    latest_robo_turn: None,
    latest_robo_loop_history: None,
    latest_robo_turn_history: None,
    active_reviewed_intent: None,
    pending_task_message_task_id: "",
    pending_task_message_stage: "",
    focused_task_message_task_id: "",
    latest_moonclaw_context: None,
    latest_moonclaw_routine_run: None,
    urdf_import_source: default_urdf_import_source(),
    urdf_editor_command: "update-joint-limit",
    urdf_editor_joint_name: "",
    urdf_editor_joint_type: "fixed",
    urdf_editor_link_name: "",
    urdf_editor_child_link_name: "",
    urdf_editor_new_name: "",
    urdf_editor_visual_index: "0",
    urdf_editor_collision_index: "0",
    urdf_editor_xyz: "0 0 0",
    urdf_editor_rpy: "0 0 0",
    urdf_editor_axis_xyz: "0 0 1",
    urdf_editor_limit_lower: "-1",
    urdf_editor_limit_upper: "1",
    urdf_editor_limit_effort: "10",
    urdf_editor_limit_velocity: "1",
    urdf_editor_dynamics_damping: "0",
    urdf_editor_dynamics_friction: "0",
    urdf_editor_mimic_joint: "",
    urdf_editor_mimic_multiplier: "1",
    urdf_editor_mimic_offset: "0",
    urdf_editor_calibration_rising: "",
    urdf_editor_calibration_falling: "",
    urdf_editor_safety_soft_lower: "",
    urdf_editor_safety_soft_upper: "",
    urdf_editor_safety_k_position: "",
    urdf_editor_safety_k_velocity: "",
    urdf_editor_inertial_mass: "1",
    urdf_editor_inertial_ixx: "1",
    urdf_editor_inertial_ixy: "0",
    urdf_editor_inertial_ixz: "0",
    urdf_editor_inertial_iyy: "1",
    urdf_editor_inertial_iyz: "0",
    urdf_editor_inertial_izz: "1",
    urdf_editor_material_color_rgba: "0.8 0.8 0.8 1",
    urdf_editor_material_texture: "",
    urdf_editor_geometry_kind: "box",
    urdf_editor_mesh_filename: "",
    urdf_editor_mesh_scale: "1 1 1",
    urdf_editor_geometry_size: "1 1 1",
    urdf_editor_geometry_radius: "0.5",
    urdf_editor_geometry_length: "1",
    urdf_editor_extension_raw_source: "",
    urdf_editor_extension_attr_name: "",
    urdf_editor_extension_attr_value: "",
    urdf_editor_transmission_type: "",
    urdf_editor_transmission_joint: "",
    urdf_editor_transmission_actuator: "",
    urdf_editor_transmission_mechanical_reduction: "",
    urdf_editor_plugin_name: "",
    urdf_editor_plugin_filename: "",
    urdf_editor_plugin_parameter_name: "",
    urdf_editor_plugin_parameter_value: "",
    urdf_editor_plugin_parameters: [],
    urdf_editor_selected_node_id: "robot",
  }
}

///|
fn maybe_double_input(value : Double?) -> String {
  match value {
    Some(number) => "\{number}"
    None => ""
  }
}

///|
fn maybe_origin_xyz(origin : @urdf_editor.UrdfOriginNode?) -> String {
  match origin {
    Some(value) => value.xyz
    None => "0 0 0"
  }
}

///|
fn maybe_origin_rpy(origin : @urdf_editor.UrdfOriginNode?) -> String {
  match origin {
    Some(value) => value.rpy
    None => "0 0 0"
  }
}

///|
fn raw_tag_attr(raw : String, name : String) -> String {
  match raw.split_once("\{name}=\"") {
    Some((_, rest)) =>
      match rest.split_once("\"") {
        Some((value, _)) => value.to_owned()
        None => ""
      }
    None =>
      match raw.split_once("\{name}='") {
        Some((_, rest)) =>
          match rest.split_once("'") {
            Some((value, _)) => value.to_owned()
            None => ""
          }
        None => ""
      }
  }
}

///|
fn extension_default_attr_name(
  extension : @urdf_editor.UrdfExtensionNode,
) -> String {
  match extension.kind {
    "gazebo" => "reference"
    "plugin" => "name"
    "transmission" => "name"
    _ => ""
  }
}

///|
fn extension_default_attr_value(
  extension : @urdf_editor.UrdfExtensionNode,
) -> String {
  let name = extension_default_attr_name(extension)
  if name == "" {
    ""
  } else {
    raw_tag_attr(extension.raw, name)
  }
}

///|
fn first_extension_tag_text(
  source : String,
  extension : @urdf_editor.UrdfExtensionNode,
  tag_name : String,
) -> String {
  let body = source[extension.source_span.start:extension.source_span.end]
  match body.split_once("<\{tag_name}") {
    Some((_, rest)) =>
      match rest.split_once(">") {
        Some((_, after_open)) =>
          match after_open.split_once("</\{tag_name}>") {
            Some((value, _)) => value.trim().to_owned()
            None => ""
          }
        None => ""
      }
    None => ""
  }
}

///|
fn first_extension_tag_attr(
  source : String,
  extension : @urdf_editor.UrdfExtensionNode,
  tag_name : String,
  attr_name : String,
) -> String {
  let body = source[extension.source_span.start:extension.source_span.end]
  match body.split_once("<\{tag_name}") {
    Some((_, rest)) =>
      match rest.split_once(">") {
        Some((tag, _)) => raw_tag_attr(tag.to_owned(), attr_name)
        None => ""
      }
    None => ""
  }
}

///|
fn first_plugin_body(
  source : String,
  extension : @urdf_editor.UrdfExtensionNode,
) -> String {
  let body = source[extension.source_span.start:extension.source_span.end]
  match body.split_once("<plugin") {
    Some((_, rest)) =>
      match rest.split_once(">") {
        Some((_, after_open)) =>
          match after_open.split_once("</plugin>") {
            Some((plugin_body, _)) => plugin_body.to_owned()
            None => ""
          }
        None => ""
      }
    None => ""
  }
}

///|
fn select_urdf_editor_node(
  model : AppModel,
  document : @urdf_editor.UrdfDocument,
  node_id : String,
) -> AppModel {
  for joint in document.joints {
    if joint.node_id == node_id {
      let limit = joint.limit
      return {
        ..model,
        urdf_editor_selected_node_id: node_id,
        urdf_editor_command: "update-joint-limit",
        urdf_editor_joint_name: joint.name,
        urdf_editor_joint_type: joint.joint_type,
        urdf_editor_link_name: joint.parent_link,
        urdf_editor_child_link_name: joint.child_link,
        urdf_editor_new_name: joint.name,
        urdf_editor_xyz: maybe_origin_xyz(joint.origin),
        urdf_editor_rpy: maybe_origin_rpy(joint.origin),
        urdf_editor_axis_xyz: joint.axis,
        urdf_editor_limit_lower: match limit {
          Some(value) => maybe_double_input(value.lower)
          None => ""
        },
        urdf_editor_limit_upper: match limit {
          Some(value) => maybe_double_input(value.upper)
          None => ""
        },
        urdf_editor_limit_effort: match limit {
          Some(value) => maybe_double_input(value.effort)
          None => ""
        },
        urdf_editor_limit_velocity: match limit {
          Some(value) => maybe_double_input(value.velocity)
          None => ""
        },
        urdf_editor_dynamics_damping: match joint.dynamics {
          Some(value) => maybe_double_input(value.damping)
          None => ""
        },
        urdf_editor_dynamics_friction: match joint.dynamics {
          Some(value) => maybe_double_input(value.friction)
          None => ""
        },
        urdf_editor_mimic_joint: match joint.mimic {
          Some(value) => value.target_joint
          None => ""
        },
        urdf_editor_mimic_multiplier: match joint.mimic {
          Some(value) => maybe_double_input(value.multiplier)
          None => ""
        },
        urdf_editor_mimic_offset: match joint.mimic {
          Some(value) => maybe_double_input(value.offset)
          None => ""
        },
        urdf_editor_calibration_rising: match joint.calibration {
          Some(value) => maybe_double_input(value.rising)
          None => ""
        },
        urdf_editor_calibration_falling: match joint.calibration {
          Some(value) => maybe_double_input(value.falling)
          None => ""
        },
        urdf_editor_safety_soft_lower: match joint.safety_controller {
          Some(value) => maybe_double_input(value.soft_lower_limit)
          None => ""
        },
        urdf_editor_safety_soft_upper: match joint.safety_controller {
          Some(value) => maybe_double_input(value.soft_upper_limit)
          None => ""
        },
        urdf_editor_safety_k_position: match joint.safety_controller {
          Some(value) => maybe_double_input(value.k_position)
          None => ""
        },
        urdf_editor_safety_k_velocity: match joint.safety_controller {
          Some(value) => maybe_double_input(value.k_velocity)
          None => ""
        },
      }
    }
  }
  for visual in document.visuals {
    if visual.node_id == node_id {
      return {
        ..model,
        urdf_editor_selected_node_id: node_id,
        urdf_editor_command: "update-visual-origin",
        urdf_editor_link_name: visual.link_name,
        urdf_editor_visual_index: "\{visual.index}",
        urdf_editor_xyz: maybe_origin_xyz(visual.origin),
        urdf_editor_rpy: maybe_origin_rpy(visual.origin),
        urdf_editor_geometry_kind: visual.geometry_kind,
        urdf_editor_mesh_filename: visual.mesh_filename,
        urdf_editor_mesh_scale: visual.mesh_scale,
        urdf_editor_geometry_size: visual.size,
        urdf_editor_geometry_radius: maybe_double_input(visual.radius),
        urdf_editor_geometry_length: maybe_double_input(visual.length),
      }
    }
  }
  for collision in document.collisions {
    if collision.node_id == node_id {
      return {
        ..model,
        urdf_editor_selected_node_id: node_id,
        urdf_editor_command: "update-collision-origin",
        urdf_editor_link_name: collision.link_name,
        urdf_editor_collision_index: "\{collision.index}",
        urdf_editor_xyz: maybe_origin_xyz(collision.origin),
        urdf_editor_rpy: maybe_origin_rpy(collision.origin),
        urdf_editor_geometry_kind: collision.geometry_kind,
        urdf_editor_mesh_filename: collision.mesh_filename,
        urdf_editor_mesh_scale: collision.mesh_scale,
        urdf_editor_geometry_size: collision.size,
        urdf_editor_geometry_radius: maybe_double_input(collision.radius),
        urdf_editor_geometry_length: maybe_double_input(collision.length),
      }
    }
  }
  for inertial in document.inertials {
    if inertial.node_id == node_id {
      return {
        ..model,
        urdf_editor_selected_node_id: node_id,
        urdf_editor_command: "update-inertial",
        urdf_editor_link_name: inertial.link_name,
        urdf_editor_xyz: maybe_origin_xyz(inertial.origin),
        urdf_editor_rpy: maybe_origin_rpy(inertial.origin),
        urdf_editor_inertial_mass: maybe_double_input(inertial.mass),
        urdf_editor_inertial_ixx: maybe_double_input(inertial.ixx),
        urdf_editor_inertial_ixy: maybe_double_input(inertial.ixy),
        urdf_editor_inertial_ixz: maybe_double_input(inertial.ixz),
        urdf_editor_inertial_iyy: maybe_double_input(inertial.iyy),
        urdf_editor_inertial_iyz: maybe_double_input(inertial.iyz),
        urdf_editor_inertial_izz: maybe_double_input(inertial.izz),
      }
    }
  }
  for material in document.materials {
    if material.node_id == node_id {
      return {
        ..model,
        urdf_editor_selected_node_id: node_id,
        urdf_editor_command: "update-material",
        urdf_editor_link_name: material.link_name,
        urdf_editor_visual_index: match material.visual_index {
          Some(index) => "\{index}"
          None => model.urdf_editor_visual_index
        },
        urdf_editor_material_color_rgba: material.color_rgba,
        urdf_editor_material_texture: material.texture_filename,
      }
    }
  }
  for extension in document.extensions {
    if extension.node_id == node_id {
      let plugin_parameters = plugin_parameters_from_extension(
        document.source,
        extension,
      )
      return {
        ..model,
        urdf_editor_selected_node_id: node_id,
        urdf_editor_command: if extension.kind == "transmission" {
          "update-transmission"
        } else if extension.kind == "gazebo" || extension.kind == "plugin" {
          "update-gazebo-plugin"
        } else if extension.kind == "comment" {
          "update-extension-raw"
        } else {
          "update-extension-attribute"
        },
        urdf_editor_extension_raw_source: document.source[extension.source_span.start:extension.source_span.end].to_owned(),
        urdf_editor_extension_attr_name: extension_default_attr_name(extension),
        urdf_editor_extension_attr_value: extension_default_attr_value(
          extension,
        ),
        urdf_editor_transmission_type: first_extension_tag_text(
          document.source,
          extension,
          "type",
        ),
        urdf_editor_transmission_joint: first_extension_tag_attr(
          document.source,
          extension,
          "joint",
          "name",
        ),
        urdf_editor_transmission_actuator: first_extension_tag_attr(
          document.source,
          extension,
          "actuator",
          "name",
        ),
        urdf_editor_transmission_mechanical_reduction: first_extension_tag_text(
          document.source,
          extension,
          "mechanicalReduction",
        ),
        urdf_editor_plugin_name: first_extension_tag_attr(
          document.source,
          extension,
          "plugin",
          "name",
        ),
        urdf_editor_plugin_filename: first_extension_tag_attr(
          document.source,
          extension,
          "plugin",
          "filename",
        ),
        urdf_editor_plugin_parameter_name: first_plugin_parameter_form_name(
          plugin_parameters,
        ),
        urdf_editor_plugin_parameter_value: first_plugin_parameter_form_value(
          plugin_parameters,
        ),
        urdf_editor_plugin_parameters: plugin_parameters,
      }
    }
  }
  for link in document.links {
    if link.node_id == node_id {
      return {
        ..model,
        urdf_editor_selected_node_id: node_id,
        urdf_editor_command: "rename-link",
        urdf_editor_link_name: link.name,
        urdf_editor_new_name: link.name,
      }
    }
  }
  if node_id == "robot" || node_id == "" {
    {
      ..model,
      urdf_editor_selected_node_id: "robot",
      urdf_editor_command: "add-link",
    }
  } else {
    { ..model, urdf_editor_selected_node_id: node_id, }
  }
}

///|
fn normalize_urdf_editor_selection(
  model : AppModel,
  result : UrdfEditorDocumentResult,
) -> AppModel {
  match
    @urdf_editor.select_component(
      result.document,
      model.urdf_editor_selected_node_id,
    ) {
    Some(_) => model
    None => { ..model, urdf_editor_selected_node_id: "robot", }
  }
}

///|
fn urdf_editor_result_with_session(
  current : UrdfEditorDocumentResult,
  session : @urdf_editor.UrdfEditorSession,
) -> UrdfEditorDocumentResult {
  let document = @urdf_editor.session_document(session)
  {
    model_primary: current.model_primary,
    model_path: current.model_path,
    document,
    components: @urdf_editor.component_tree(document),
    session,
  }
}

///|
fn apply_urdf_editor_session(
  model : AppModel,
  session : @urdf_editor.UrdfEditorSession,
  status : String,
) -> AppModel {
  match model.latest_urdf_editor_document {
    Some(current) => {
      let result = urdf_editor_result_with_session(current, session)
      let with_session = {
        ..model,
        latest_urdf_editor_document: Some(result),
        urdf_editor_session: Some(session),
        urdf_editor_status: status,
      }
      select_urdf_editor_node(
        with_session,
        result.document,
        session.selected_node_id,
      )
    }
    None =>
      {
        ..model,
        urdf_editor_session: Some(session),
        urdf_editor_status: status,
      }
  }
}

///|
fn latest_live_exercise_from_history(
  history : MoonroboLiveExerciseHistoryResult,
) -> MoonroboLiveExerciseResult? {
  if history.exercises.is_empty() {
    None
  } else {
    history.exercises.get(history.exercises.length() - 1)
  }
}

///|
fn update(
  dispatch : (Msg) -> @rabbita.Cmd,
  msg : Msg,
  model : AppModel,
) -> (@rabbita.Cmd, AppModel) {
  match msg {
    CommandReply(revision, reply) =>
      if revision == model.command_revision {
        update(dispatch, reply, model)
      } else {
        (@rabbita.none, model)
      }
    SelectRobotContext(robot_context) =>
      if ["workspace", "g1-simulation"].contains(robot_context) {
        (
          remember_robot_context(robot_context),
          {
            ..reset_command(model),
            robot_context,
            data_section: if robot_context == "workspace" {
              "library"
            } else if model.data_section == "library" {
              "experiments"
            } else {
              model.data_section
            },
          },
        )
      } else {
        (@rabbita.none, model)
      }
    OpenRobotReplay =>
      (@rabbita.none, { ..model, active_view: "data", data_section: "replay", })
    OpenInspection(section) =>
      (
        @rabbita.none,
        open_inspection(clear_pending_task_message(model), section),
      )
    SelectCockpitView(active_view) =>
      if ["operate", "robot", "tasks", "data", "diagnostics"].contains(
          active_view,
        ) {
        (
          @rabbita.none,
          {
            ..clear_pending_task_message(model),
            active_view,
            data_section: if active_view == "data" &&
              model.active_view != "data" &&
              model.robot_context == "workspace" {
              "library"
            } else {
              model.data_section
            },
          },
        )
      } else {
        (@rabbita.none, model)
      }
    SelectCockpitSection(value) =>
      if cockpit_sections(model.active_view).any(section => section.0 == value) {
        let selected = match model.active_view {
          "robot" => { ..model, robot_section: value, }
          "tasks" => { ..model, tasks_section: value, }
          "data" => { ..model, data_section: value, }
          "diagnostics" => { ..model, diagnostics_section: value, }
          _ => { ..model, operate_section: value, }
        }
        (@rabbita.none, clear_pending_task_message(selected))
      } else {
        (@rabbita.none, model)
      }
    RefreshSnapshot =>
      (
        fetch_snapshot(dispatch, model.source_url),
        {
          ..clear_pending_task_message(model),
          loading: true,
          error: None,
          latest_moonrobo_live_readiness: None,
          latest_platform_readiness: None,
        },
      )
    RefreshMoonData =>
      (
        fetch_moondata_status(dispatch, model.moondata_url),
        {
          ..model,
          loading_moondata: true,
          moondata_status: "Loading MoonData status",
        },
      )
    MoonDataLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_moondata: false,
          moondata_status: result.message,
          latest_moondata: Some(result),
        },
      )
    MoonDataLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_moondata: false,
          moondata_status: "MoonData status unavailable: \{error}",
        },
      )
    SnapshotLoaded(Ok(snapshot)) =>
      (
        fetch_runtime_supervisor_status(dispatch, model.runtime_supervisor_url),
        {
          ..model,
          snapshot,
          loading: false,
          error: None,
          last_source: model.source_url,
        },
      )
    RuntimeSupervisorLoaded(Ok(status)) =>
      (
        read_workspace_evidence(dispatch, model),
        { ..model, runtime_supervisor_status: status, },
      )
    RuntimeSupervisorLoaded(Err(error)) =>
      (
        read_workspace_evidence(dispatch, model),
        {
          ..model,
          runtime_supervisor_status: {
            ..model.runtime_supervisor_status,
            status: "blocked",
            ready: false,
            issues: [
              {
                code: "runtime-supervisor-rejected",
                path: model.runtime_supervisor_url,
                message: error,
              },
            ],
          },
        },
      )
    PollRuntimeHealth =>
      (
        @rabbita.batch([
          fetch_runtime_health(dispatch, model.runtime_health_url),
          fetch_runtime_log(dispatch, model.runtime_log_url),
          fetch_runtime_validation(dispatch, model.runtime_validation_url),
          fetch_platform_readiness(dispatch, model.platform_readiness_url),
          fetch_moonrobo_live_readiness(
            dispatch,
            model.moonrobo_live_readiness_url,
          ),
          fetch_platform_loop_proof(dispatch, model.platform_loop_proof_url),
          fetch_platform_proof_sessions(
            dispatch,
            model.platform_proof_sessions_url,
          ),
          fetch_live_closure(dispatch, model.live_closure_url),
          fetch_live_exercises(dispatch, model.live_exercises_url),
          fetch_task_execution_proof(dispatch, model.task_executions_url),
          fetch_robo_session(dispatch, model.robo_session_url),
          fetch_robo_loop_history(dispatch, model.robo_loops_url),
          fetch_robo_turn_history(dispatch, model.robo_turns_url),
          schedule_runtime_health_poll(dispatch),
          fetch_urdf_editor_document(dispatch, model.urdf_editor_document_url),
        ]),
        {
          ..model,
          runtime_health_status: "Polling runtime health",
          runtime_validation_status: "Polling runtime validation",
          platform_readiness_status: "Loading platform readiness",
          moonrobo_live_readiness_status: "Loading live readiness",
          live_closure_status: "Loading live closure",
          live_exercise_history_status: "Loading live-exercise history",
          robo_session_status: "Loading Robo session",
          robo_loop_history_status: "Loading Robo loop history",
          robo_turn_history_status: "Loading Robo turn history",
        },
      )
    RuntimeHealthLoaded(Ok(health)) => {
      let next_model = {
        ..model,
        latest_runtime_health: Some(health),
        runtime_health_status: "Runtime health \{health.status}; telemetry \{health.telemetry_status}",
      }
      (
        runtime_health_task_status_command(dispatch, next_model, health),
        next_model,
      )
    }
    RuntimeHealthLoaded(Err(error)) =>
      (
        @rabbita.none,
        { ..model, runtime_health_status: "Runtime health rejected: \{error}", },
      )
    RuntimeLogLoaded(Ok(log)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_runtime_log: Some(log),
          runtime_log_status: if log.exists == "true" {
            "Runtime log \{log.status}; \{log.line_count} lines"
          } else {
            "Runtime log unavailable"
          },
        },
      )
    RuntimeLogLoaded(Err(error)) =>
      (
        @rabbita.none,
        { ..model, runtime_log_status: "Runtime log rejected: \{error}", },
      )
    RuntimeValidationLoaded(Ok(validation)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_runtime_validation: Some(validation),
          runtime_validation_status: "Runtime validation \{validation.status}; failures \{validation.fail_count}",
        },
      )
    RuntimeValidationLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          runtime_validation_status: "Runtime validation rejected: \{error}",
        },
      )
    ValidateRuntimeSession =>
      (
        submit_runtime_validation_session(
          dispatch,
          model.runtime_validation_session_url,
        ),
        {
          ..model,
          validating_runtime_session: true,
          runtime_validation_session_status: "Running runtime validation session",
        },
      )
    RuntimeValidationSessionLoaded(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_runtime_validation(dispatch, model.runtime_validation_url),
          fetch_runtime_calibration(
            dispatch, "/api/moonclaw/runtime-calibration/latest",
          ),
          fetch_platform_readiness(dispatch, model.platform_readiness_url),
          fetch_moonrobo_live_readiness(
            dispatch,
            model.moonrobo_live_readiness_url,
          ),
          fetch_platform_loop_proof(dispatch, model.platform_loop_proof_url),
          fetch_platform_proof_sessions(
            dispatch,
            model.platform_proof_sessions_url,
          ),
          fetch_live_closure(dispatch, model.live_closure_url),
          fetch_live_exercises(dispatch, model.live_exercises_url),
          fetch_task_execution_proof(dispatch, model.task_executions_url),
        ]),
        {
          ..model,
          validating_runtime_session: false,
          latest_runtime_validation_session: Some(result),
          runtime_validation_session_status: result.message,
          runtime_validation_status: result.message,
        },
      )
    RuntimeValidationSessionLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          validating_runtime_session: false,
          runtime_validation_session_status: "Runtime validation session rejected: \{error}",
        },
      )
    PlatformReadinessLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_platform_readiness: Some(result.report),
          latest_platform_readiness_plan: result.plan,
          platform_readiness_status: "Platform readiness \{result.report.status}; \{result.report.pass_count} pass / \{result.report.fail_count} fail",
        },
      )
    PlatformReadinessLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          platform_readiness_status: "Platform readiness rejected: \{error}",
        },
      )
    MoonroboLiveReadinessLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_moonrobo_live_readiness: Some(result),
          moonrobo_live_readiness_status: "Live readiness \{result.status}; next \{result.next_method} \{result.next_route}",
        },
      )
    MoonroboLiveReadinessLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          moonrobo_live_readiness_status: "Live readiness rejected: \{error}",
        },
      )
    PlatformLoopProofLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_platform_loop_proof: Some(result),
          platform_loop_proof_status: "Loop proof \{result.status}; \{result.completed_count} / \{result.total_count} checks; \{result.percent}%",
        },
      )
    PlatformLoopProofLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          platform_loop_proof_status: "Loop proof rejected: \{error}",
        },
      )
    ProofSessionsLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_platform_proof_sessions: Some(result),
          platform_proof_sessions_status: result.message,
        },
      )
    ProofSessionsLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          platform_proof_sessions_status: "Proof-session history rejected: \{error}",
        },
      )
    LiveClosureLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_live_closure: Some(result),
          live_closure_status: "Live closure \{result.status}; missing \{result.missing_count}; next \{result.next_route}",
        },
      )
    LiveClosureLoaded(Err(error)) =>
      (
        @rabbita.none,
        { ..model, live_closure_status: "Live closure rejected: \{error}", },
      )
    LiveExercisesLoaded(Ok(result)) => {
      let latest = latest_live_exercise_from_history(result)
      (
        @rabbita.none,
        {
          ..model,
          latest_live_exercise_history: Some(result),
          latest_live_exercise: latest,
          live_exercise_history_status: result.message,
          live_exercise_status: match latest {
            Some(exercise) =>
              "Latest live exercise \{exercise.status}; command \{exercise.command_status}; proof \{exercise.proof_status}; next \{exercise.next_route}"
            None => model.live_exercise_status
          },
        },
      )
    }
    LiveExercisesLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          live_exercise_history_status: "Live-exercise history rejected: \{error}",
        },
      )
    RunProofSession =>
      (
        submit_platform_proof_session(
          dispatch,
          model.platform_proof_session_url,
          model,
        ),
        {
          ..model,
          running_proof_session: true,
          platform_proof_session_status: "Running sustained proof session",
        },
      )
    ProofSessionRan(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_platform_readiness(dispatch, model.platform_readiness_url),
          fetch_moonrobo_live_readiness(
            dispatch,
            model.moonrobo_live_readiness_url,
          ),
          fetch_platform_loop_proof(dispatch, model.platform_loop_proof_url),
          fetch_platform_proof_sessions(
            dispatch,
            model.platform_proof_sessions_url,
          ),
          fetch_live_closure(dispatch, model.live_closure_url),
          fetch_live_exercises(dispatch, model.live_exercises_url),
          fetch_task_execution_proof(dispatch, model.task_executions_url),
          fetch_task_messages(dispatch, model.task_message_ledger_url),
          fetch_task_conversation(dispatch, model.task_conversation_url),
          fetch_robo_session(dispatch, model.robo_session_url),
          fetch_robo_loop_history(dispatch, model.robo_loops_url),
          fetch_robo_turn_history(dispatch, model.robo_turns_url),
          fetch_moongate_status(dispatch, model.moongate_url),
          fetch_platform_queue(dispatch, model.platform_queue_url),
        ]),
        {
          ..model,
          running_proof_session: false,
          latest_platform_proof_session: Some(result),
          platform_proof_session_status: "Proof session \{result.status}; \{result.attempted_count} / \{result.requested_iterations} attempt(s)",
        },
      )
    ProofSessionRan(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          running_proof_session: false,
          platform_proof_session_status: "Proof session rejected: \{error}",
        },
      )
    ProveLoop =>
      (
        submit_platform_prove_loop(
          dispatch,
          model.platform_prove_loop_url,
          model,
        ),
        {
          ..model,
          proving_loop: true,
          platform_loop_proof_status: "Proving closed loop",
        },
      )
    LoopProven(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_platform_readiness(dispatch, model.platform_readiness_url),
          fetch_moonrobo_live_readiness(
            dispatch,
            model.moonrobo_live_readiness_url,
          ),
          fetch_platform_proof_sessions(
            dispatch,
            model.platform_proof_sessions_url,
          ),
          fetch_live_closure(dispatch, model.live_closure_url),
          fetch_live_exercises(dispatch, model.live_exercises_url),
          fetch_task_execution_proof(dispatch, model.task_executions_url),
          fetch_task_messages(dispatch, model.task_message_ledger_url),
          fetch_task_conversation(dispatch, model.task_conversation_url),
          fetch_robo_session(dispatch, model.robo_session_url),
          fetch_robo_loop_history(dispatch, model.robo_loops_url),
          fetch_robo_turn_history(dispatch, model.robo_turns_url),
          fetch_moongate_status(dispatch, model.moongate_url),
          fetch_platform_queue(dispatch, model.platform_queue_url),
        ]),
        {
          ..model,
          proving_loop: false,
          latest_platform_loop_proof: Some(result),
          platform_loop_proof_status: "Loop proof \{result.status}; \{result.completed_count} / \{result.total_count} checks; \{result.percent}%",
        },
      )
    LoopProven(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          proving_loop: false,
          platform_loop_proof_status: "Loop proof rejected: \{error}",
        },
      )
    TaskExecutionProofLoaded(Ok(result)) =>
      (@rabbita.none, { ..model, latest_task_execution_proof: Some(result), })
    TaskExecutionProofLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_task_execution_proof: Some({
            message: "Execution proof rejected: \{error}",
            execution_count: "0",
            verified_count: "0",
            latest_snapshot_id: "",
            latest_status: "error",
            latest_task_id: "-",
            latest_bridge_status: "-",
            latest_runtime_status: "-",
            latest_runtime_health_persisted: "false",
          }),
        },
      )
    BootstrapPlatform =>
      (
        submit_platform_bootstrap(dispatch, model.platform_bootstrap_url),
        {
          ..model,
          bootstrapping_platform: true,
          platform_readiness_status: "Bootstrapping non-physical platform substrate",
        },
      )
    PlatformBootstrapped(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_platform_readiness(dispatch, model.platform_readiness_url),
          fetch_moonrobo_live_readiness(
            dispatch,
            model.moonrobo_live_readiness_url,
          ),
          fetch_platform_loop_proof(dispatch, model.platform_loop_proof_url),
          fetch_platform_proof_sessions(
            dispatch,
            model.platform_proof_sessions_url,
          ),
          fetch_live_closure(dispatch, model.live_closure_url),
          fetch_live_exercises(dispatch, model.live_exercises_url),
          fetch_task_execution_proof(dispatch, model.task_executions_url),
          fetch_task_messages(dispatch, model.task_message_ledger_url),
          fetch_task_conversation(dispatch, model.task_conversation_url),
          fetch_moongate_status(dispatch, model.moongate_url),
        ]),
        {
          ..model,
          bootstrapping_platform: false,
          platform_readiness_status: result.message,
        },
      )
    PlatformBootstrapped(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          bootstrapping_platform: false,
          platform_readiness_status: "Platform bootstrap rejected: \{error}",
        },
      )
    ProveRuntime =>
      (
        submit_platform_runtime_proof(
          dispatch,
          model.platform_runtime_proof_url,
          model,
        ),
        {
          ..model,
          proving_runtime: true,
          platform_readiness_status: "Submitting one-to-one runtime proof",
        },
      )
    RuntimeProven(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_platform_readiness(dispatch, model.platform_readiness_url),
          fetch_moonrobo_live_readiness(
            dispatch,
            model.moonrobo_live_readiness_url,
          ),
          fetch_platform_loop_proof(dispatch, model.platform_loop_proof_url),
          fetch_platform_proof_sessions(
            dispatch,
            model.platform_proof_sessions_url,
          ),
          fetch_task_execution_proof(dispatch, model.task_executions_url),
          fetch_runtime_health(dispatch, model.runtime_health_url),
          fetch_task_messages(dispatch, model.task_message_ledger_url),
          fetch_task_conversation(dispatch, model.task_conversation_url),
          fetch_moongate_status(dispatch, model.moongate_url),
          fetch_platform_queue(dispatch, model.platform_queue_url),
        ]),
        {
          ..model,
          proving_runtime: false,
          platform_readiness_status: result.message,
          runtime_health_status: result.message,
        },
      )
    RuntimeProven(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          proving_runtime: false,
          platform_readiness_status: "Runtime proof rejected: \{error}",
        },
      )
    ImportUrdfModel =>
      if model.urdf_import_source.trim() == "" {
        (
          @rabbita.none,
          { ..model, urdf_import_status: "URDF source path is required", },
        )
      } else {
        (
          submit_urdf_import(dispatch, model.urdf_import_url, model),
          {
            ..model,
            importing_urdf_model: true,
            urdf_import_status: "Importing URDF model",
          },
        )
      }
    UrdfModelImported(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_snapshot(dispatch, model.source_url),
          fetch_platform_readiness(dispatch, model.platform_readiness_url),
          fetch_moonrobo_live_readiness(
            dispatch,
            model.moonrobo_live_readiness_url,
          ),
          fetch_platform_loop_proof(dispatch, model.platform_loop_proof_url),
          fetch_moongate_status(dispatch, model.moongate_url),
          fetch_urdf_editor_document(dispatch, model.urdf_editor_document_url),
          fetch_urdf_editor_history(dispatch, model.urdf_editor_history_url),
        ]),
        {
          ..model,
          loading: true,
          importing_urdf_model: false,
          latest_urdf_import: Some(result),
          urdf_import_status: "\{result.message}; meshes \{result.mesh_count}; model \{result.model_primary}",
        },
      )
    UrdfModelImported(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          importing_urdf_model: false,
          urdf_import_status: "URDF import rejected: \{error}",
        },
      )
    RefreshUrdfEditorDocument =>
      (
        @rabbita.batch([
          fetch_urdf_editor_document(dispatch, model.urdf_editor_document_url),
          fetch_urdf_editor_history(dispatch, model.urdf_editor_history_url),
        ]),
        {
          ..model,
          loading_urdf_editor_document: true,
          loading_urdf_editor_history: true,
          urdf_editor_status: "Loading URDF document",
        },
      )
    UrdfEditorDocumentLoaded(Ok(result)) =>
      (
        @rabbita.none,
        normalize_urdf_editor_selection(
          {
            ..model,
            loading_urdf_editor_document: false,
            latest_urdf_editor_document: Some(result),
            urdf_editor_session: Some(result.session),
            urdf_editor_status: "Loaded \{result.document.links.length()} links, \{result.document.joints.length()} joints, \{result.document.visuals.length()} visuals, \{result.document.collisions.length()} collisions, \{result.document.inertials.length()} inertials, \{result.document.materials.length()} materials",
          },
          result,
        ),
      )
    UrdfEditorDocumentLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_urdf_editor_document: false,
          urdf_editor_status: "URDF document rejected: \{error}",
        },
      )
    RefreshUrdfEditorHistory =>
      (
        fetch_urdf_editor_history(dispatch, model.urdf_editor_history_url),
        {
          ..model,
          loading_urdf_editor_history: true,
          urdf_editor_status: "Loading URDF edit history",
        },
      )
    UrdfEditorHistoryLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_urdf_editor_history: false,
          latest_urdf_editor_history: Some(result),
          urdf_editor_status: "Loaded \{result.receipt_count} saved URDF edit receipt(s)",
        },
      )
    UrdfEditorHistoryLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_urdf_editor_history: false,
          urdf_editor_status: "URDF edit history rejected: \{error}",
        },
      )
    CompareUrdfEditorReceipt(edit_id, compare_mode) =>
      (
        fetch_urdf_editor_compare(
          dispatch,
          model.urdf_editor_compare_url,
          edit_id,
          compare_mode,
        ),
        {
          ..model,
          loading_urdf_editor_compare: true,
          urdf_editor_status: "Loading URDF \{compare_mode} diff \{edit_id}",
        },
      )
    UrdfEditorCompareLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_urdf_editor_compare: false,
          latest_urdf_editor_compare: Some(result),
          urdf_editor_status: "Loaded \{result.compare_mode} diff for URDF edit \{result.receipt.edit_id}",
        },
      )
    UrdfEditorCompareLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_urdf_editor_compare: false,
          urdf_editor_status: "URDF receipt diff rejected: \{error}",
        },
      )
    PreviewUrdfEditorEdit =>
      (
        submit_urdf_editor_edit(
          dispatch,
          model.urdf_editor_edit_url,
          model,
          save=false,
        ),
        {
          ..model,
          submitting_urdf_editor_edit: true,
          urdf_editor_status: "Previewing URDF edit",
        },
      )
    SaveUrdfEditorEdit =>
      (
        submit_urdf_editor_edit(
          dispatch,
          model.urdf_editor_edit_url,
          model,
          save=true,
        ),
        {
          ..model,
          submitting_urdf_editor_edit: true,
          urdf_editor_status: "Saving URDF edit",
        },
      )
    SaveUrdfEditorSession =>
      (
        submit_urdf_editor_session_save(
          dispatch,
          model.urdf_editor_edit_url,
          model,
        ),
        {
          ..model,
          submitting_urdf_editor_edit: true,
          urdf_editor_status: "Saving URDF editor session",
        },
      )
    UndoUrdfEditorSession =>
      match model.urdf_editor_session {
        Some(session) =>
          match @urdf_editor.undo_session(session) {
            Some(previous) =>
              (
                @rabbita.none,
                apply_urdf_editor_session(
                  model, previous, "Undid URDF editor session step",
                ),
              )
            None =>
              (
                @rabbita.none,
                { ..model, urdf_editor_status: "No URDF editor undo step", },
              )
          }
        None =>
          (
            @rabbita.none,
            { ..model, urdf_editor_status: "No URDF editor session loaded", },
          )
      }
    RedoUrdfEditorSession =>
      match model.urdf_editor_session {
        Some(session) =>
          match @urdf_editor.redo_session(session) {
            Some(next) =>
              (
                @rabbita.none,
                apply_urdf_editor_session(
                  model, next, "Redid URDF editor session step",
                ),
              )
            None =>
              (
                @rabbita.none,
                { ..model, urdf_editor_status: "No URDF editor redo step", },
              )
          }
        None =>
          (
            @rabbita.none,
            { ..model, urdf_editor_status: "No URDF editor session loaded", },
          )
      }
    UrdfEditorEditSubmitted(Ok(result)) => {
      let receipt_path = if result.receipt_path == "" {
        "-"
      } else {
        result.receipt_path
      }
      (
        if result.persisted {
          fetch_urdf_editor_history(dispatch, model.urdf_editor_history_url)
        } else {
          @rabbita.none
        },
        apply_urdf_editor_session(
          {
            ..model,
            submitting_urdf_editor_edit: false,
            loading_urdf_editor_document: false,
            latest_urdf_editor_edit: Some(result),
          },
          result.session,
          "\{result.edit.message}; persisted \{result.persisted}; receipt \{receipt_path}",
        ),
      )
    }
    UrdfEditorEditSubmitted(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          submitting_urdf_editor_edit: false,
          urdf_editor_status: "URDF edit rejected: \{error}",
        },
      )
    RevertUrdfEditorEdit =>
      (
        submit_urdf_editor_revert(dispatch, model.urdf_editor_revert_url),
        {
          ..model,
          reverting_urdf_editor_edit: true,
          urdf_editor_status: "Reverting latest URDF edit",
        },
      )
    RestoreUrdfEditorReceipt(edit_id, source_side) =>
      (
        submit_urdf_editor_restore(
          dispatch,
          model.urdf_editor_restore_url,
          edit_id,
          source_side,
        ),
        {
          ..model,
          reverting_urdf_editor_edit: true,
          urdf_editor_status: "Restoring \{source_side} snapshot for \{edit_id}",
        },
      )
    UrdfEditorEditReverted(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_urdf_editor_document(dispatch, model.urdf_editor_document_url),
          fetch_urdf_editor_history(dispatch, model.urdf_editor_history_url),
        ]),
        {
          ..model,
          reverting_urdf_editor_edit: false,
          loading_urdf_editor_document: true,
          loading_urdf_editor_history: true,
          latest_urdf_editor_revert: Some(result),
          urdf_editor_status: result.message,
        },
      )
    UrdfEditorEditReverted(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          reverting_urdf_editor_edit: false,
          urdf_editor_status: "URDF revert rejected: \{error}",
        },
      )
    PrepareRuntimeLaunch =>
      (
        submit_runtime_launch(dispatch, model.runtime_supervisor_launch_url),
        {
          ..model,
          preparing_runtime_launch: true,
          runtime_launch_status: "Preparing runtime supervisor launch receipt",
        },
      )
    RuntimeLaunchPrepared(Ok(result)) =>
      (
        fetch_snapshot(dispatch, model.source_url),
        {
          ..model,
          loading: true,
          preparing_runtime_launch: false,
          runtime_launch_status: result.message,
        },
      )
    RuntimeLaunchPrepared(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          preparing_runtime_launch: false,
          runtime_launch_status: "Runtime launch rejected: \{error}",
        },
      )
    StartRuntime =>
      (
        submit_runtime_start(dispatch, model.runtime_supervisor_start_url),
        {
          ..model,
          starting_runtime: true,
          runtime_launch_status: "Starting runtime supervisor",
        },
      )
    RuntimeStarted(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_snapshot(dispatch, model.source_url),
          fetch_runtime_health(dispatch, model.runtime_health_url),
          fetch_runtime_log(dispatch, model.runtime_log_url),
          fetch_runtime_validation(dispatch, model.runtime_validation_url),
        ]),
        {
          ..model,
          loading: true,
          starting_runtime: false,
          runtime_launch_status: result.message,
        },
      )
    RuntimeStarted(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          starting_runtime: false,
          runtime_launch_status: "Runtime start rejected: \{error}",
        },
      )
    StopRuntime =>
      (
        submit_runtime_stop(dispatch, model.runtime_supervisor_stop_url),
        {
          ..model,
          stopping_runtime: true,
          runtime_launch_status: "Stopping runtime supervisor",
        },
      )
    RuntimeStopped(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_snapshot(dispatch, model.source_url),
          fetch_runtime_health(dispatch, model.runtime_health_url),
          fetch_runtime_log(dispatch, model.runtime_log_url),
          fetch_runtime_validation(dispatch, model.runtime_validation_url),
        ]),
        {
          ..model,
          loading: true,
          stopping_runtime: false,
          runtime_launch_status: result.message,
        },
      )
    RuntimeStopped(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          stopping_runtime: false,
          runtime_launch_status: "Runtime stop rejected: \{error}",
        },
      )
    EmergencyStopRuntime => {
      // A slow snapshot read must never block the dedicated emergency path.
      // Suppress only a duplicate while this request itself is still pending.
      if model.stopping_emergency {
        return (@rabbita.none, model)
      }
      (
        submit_runtime_emergency_stop(
          dispatch,
          model.runtime_emergency_stop_url,
        ),
        {
          ..model,
          stopping_emergency: true,
          emergency_stop_status: Some("Sending emergency stop"),
          runtime_launch_status: "Sending emergency stop",
        },
      )
    }
    RuntimeEmergencyStopped(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_snapshot(dispatch, model.source_url),
          fetch_runtime_health(dispatch, model.runtime_health_url),
          fetch_runtime_log(dispatch, model.runtime_log_url),
          fetch_runtime_validation(dispatch, model.runtime_validation_url),
        ]),
        {
          ..model,
          loading: true,
          stopping_emergency: false,
          emergency_stop_status: Some(result.message),
          runtime_launch_status: result.message,
        },
      )
    RuntimeEmergencyStopped(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          stopping_emergency: false,
          emergency_stop_status: Some("Emergency stop rejected: \{error}"),
          runtime_launch_status: "Emergency stop rejected: \{error}",
        },
      )
    SnapshotLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading: false,
          error: Some(error),
          last_source: "sample fallback",
        },
      )
    MoonGateLoaded(Ok(status)) =>
      (
        fetch_platform_queue(dispatch, model.platform_queue_url),
        {
          ..model,
          moongate_status: status,
          platform_queue_status: "Refreshing MoonRobo platform queue",
        },
      )
    MoonGateLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          platform_queue_status: "MoonGate status rejected: \{error}",
        },
      )
    WorkQueueLoaded(Ok(queue)) =>
      (
        runtime_calibration_command_for_queue(dispatch, queue),
        {
          ..model,
          platform_queue: queue,
          platform_queue_status: "Loaded \{queue.item_count} work item(s)",
          latest_runtime_calibration: if !queue.items.is_empty() &&
            queue.items[0].kind == "calibrate-runtime" {
            model.latest_runtime_calibration
          } else {
            None
          },
          runtime_calibration_status: if !queue.items.is_empty() &&
            queue.items[0].kind == "calibrate-runtime" {
            "Loading runtime calibration plan"
          } else {
            "Runtime calibration not loaded"
          },
        },
      )
    WorkQueueLoaded(Err(error)) =>
      (
        @rabbita.none,
        { ..model, platform_queue_status: "Platform queue rejected: \{error}", },
      )
    RuntimeCalibrationLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_runtime_calibration: Some(result),
          runtime_calibration_status: result.message,
        },
      )
    RuntimeCalibrationLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          runtime_calibration_status: "Runtime calibration rejected: \{error}",
        },
      )
    ResolveRuntimeCalibration =>
      (
        submit_runtime_calibration_resolution(
          dispatch,
          model.runtime_calibration_resolution_url,
          model,
        ),
        {
          ..model,
          resolving_runtime_calibration: true,
          runtime_calibration_status: "Persisting runtime calibration resolution",
        },
      )
    RuntimeCalibrationResolved(Ok(result)) =>
      (
        @rabbita.batch([
          submit_runtime_validation_session(
            dispatch,
            result.next_validation_route,
          ),
          fetch_platform_queue(dispatch, model.platform_queue_url),
          fetch_platform_readiness(dispatch, model.platform_readiness_url),
          fetch_platform_loop_proof(dispatch, model.platform_loop_proof_url),
        ]),
        {
          ..model,
          resolving_runtime_calibration: false,
          validating_runtime_session: true,
          latest_runtime_calibration_resolution: Some(result),
          runtime_calibration_status: result.message,
          runtime_validation_session_status: "Revalidating after runtime calibration resolution",
        },
      )
    RuntimeCalibrationResolved(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          resolving_runtime_calibration: false,
          runtime_calibration_status: "Runtime calibration resolution rejected: \{error}",
        },
      )
    OpenTaskMessageReview =>
      match task_message_review_route(model) {
        Some(route) =>
          (
            fetch_task_message_review(dispatch, route),
            {
              ..model,
              loading_task_message_review: true,
              task_message_review_status: "Loading task-message review",
            },
          )
        None =>
          (
            @rabbita.none,
            {
              ..model,
              task_message_review_status: "No task-message review action selected",
            },
          )
      }
    OpenTaskMessageReviewRoute(route) =>
      (
        fetch_task_message_review(dispatch, route),
        {
          ..model,
          loading_task_message_review: true,
          task_message_review_status: "Loading task-message review",
        },
      )
    ContinueTaskMessage(task_id, stage) =>
      if !task_message_stage_is_continuable(stage) {
        (
          @rabbita.none,
          {
            ..model,
            task_message_review_status: "Task message \{task_id} has no runnable next step",
          },
        )
      } else {
        let next_model = {
          ..model,
          pending_task_message_task_id: task_id,
          pending_task_message_stage: stage,
        }
        match model.latest_task_message_review {
          Some(review) if review.task_id == task_id =>
            (
              fetch_task_message_status(
                dispatch,
                step=true,
                task_message_status_route(task_id),
              ),
              {
                ..next_model,
                task_message_review_status: "Checking task-message next step",
              },
            )
          _ =>
            (
              fetch_task_message_review(
                dispatch,
                task_message_detail_route(task_id),
              ),
              {
                ..next_model,
                loading_task_message_review: true,
                task_message_review_status: "Opening task-message next step",
              },
            )
        }
      }
    TaskMessageReviewLoaded(Ok(result)) =>
      (
        fetch_task_message_status(
          dispatch,
          task_message_status_route(result.task_id),
          step=model.pending_task_message_task_id == result.task_id,
        ),
        {
          ..model,
          loading_task_message_review: false,
          task_message_review_status: result.message,
          latest_task_message_review: Some(result),
        },
      )
    TaskMessageReviewLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..clear_pending_task_message(model),
          loading_task_message_review: false,
          task_message_review_status: "Task-message review rejected: \{error}",
        },
      )
    TaskMessageStatusLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_task_message_status: Some(result),
          task_message_review_status: result.message,
        },
      )
    TaskStepChecked(Ok(result)) => {
      let next_model = {
        ..model,
        latest_task_message_status: Some(result),
        task_message_review_status: result.message,
      }
      if model.pending_task_message_task_id != "" &&
        model.pending_task_message_task_id == result.task_id {
        continue_task_message_step(dispatch, next_model, result)
      } else {
        (@rabbita.none, next_model)
      }
    }
    TaskStepChecked(Err(error)) | TaskMessageStatusLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..clear_pending_task_message(model),
          task_message_review_status: "Task-message status rejected: \{error}",
        },
      )
    EvaluateReviewedIntent =>
      match model.latest_task_message_review {
        Some({ intent_draft: Some(draft), task_id, .. }) => {
          let active_model = {
            ..reset_command(model),
            active_reviewed_intent: Some(draft),
          }
          (
            submit_intent(
              dispatch,
              task_message_evaluate_route(task_id),
              active_model,
              receipt_id=draft.receipt_id,
            ),
            {
              ..active_model,
              evaluating: true,
              intent_status: "Evaluating reviewed task intent",
            },
          )
        }
        Some(_) =>
          (
            @rabbita.none,
            {
              ..model,
              intent_status: "Reviewed task does not include an evaluable intent draft",
            },
          )
        None =>
          (
            @rabbita.none,
            { ..model, intent_status: "No reviewed task intent is selected", },
          )
      }
    EvaluateWalk => {
      let fresh = reset_command(model)
      (
        submit_intent(dispatch, model.intent_url, fresh),
        { ..fresh, evaluating: true, intent_status: "Evaluating walk intent", },
      )
    }
    IntentEvaluated(Ok(message)) => {
      let next_model = {
        ..model,
        loading: active_task_message_id(model) is None,
        evaluating: false,
        walk_evaluated: model.active_reviewed_intent is None,
        intent_status: message.message,
        dry_run_receipt_id: if message.dry_run_receipt_id == "" {
          model.dry_run_receipt_id
        } else {
          message.dry_run_receipt_id
        },
        approval_id: if message.approval_id == "" {
          model.approval_id
        } else {
          message.approval_id
        },
      }
      (reviewed_status_or_snapshot(dispatch, model), next_model)
    }
    IntentEvaluated(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          evaluating: false,
          intent_status: "Intent rejected: \{error}",
        },
      )
    CollectDryRun => {
      guard model.active_reviewed_intent is None else {
        return (@rabbita.none, model)
      }
      (
        submit_intent(
          dispatch,
          model.dry_run_url,
          model,
          receipt_id=active_receipt_id(model, "dry-run"),
        ),
        {
          ..model,
          collecting_dry_run: true,
          dry_run_receipt_id: "",
          approval_id: "",
          intent_status: "Collecting dry-run evidence",
        },
      )
    }
    DryRunCollected(Ok(message)) =>
      (
        reviewed_status_or_snapshot(dispatch, model),
        {
          ..model,
          loading: active_task_message_id(model) is None,
          collecting_dry_run: false,
          intent_status: message.message,
          dry_run_receipt_id: message.dry_run_receipt_id,
          approval_id: "",
        },
      )
    DryRunCollected(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          collecting_dry_run: false,
          intent_status: "Dry run rejected: \{error}",
        },
      )
    ApproveWalk => {
      guard model.active_reviewed_intent is None &&
        model.dry_run_receipt_id != "" else {
        return (@rabbita.none, model)
      }
      (
        submit_intent(
          dispatch,
          model.approval_url,
          model,
          receipt_id=active_receipt_id(model, "approval"),
        ),
        { ..model, approving: true, intent_status: "Recording approval", },
      )
    }
    ApprovalRecorded(Ok(message)) =>
      (
        reviewed_status_or_snapshot(dispatch, model),
        {
          ..model,
          loading: active_task_message_id(model) is None,
          approving: false,
          intent_status: message.message,
          dry_run_receipt_id: message.dry_run_receipt_id,
          approval_id: message.approval_id,
        },
      )
    ApprovalRecorded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          approving: false,
          intent_status: "Approval rejected: \{error}",
        },
      )
    ExecuteWalk =>
      if operator_block(model) is Some(_) ||
        model.robot_context != "workspace" ||
        model.active_reviewed_intent is Some(_) ||
        !model.walk_evaluated ||
        model.collecting_dry_run ||
        model.approving ||
        model.evaluating ||
        model.executing ||
        model.walk_executed ||
        model.approval_id == "" ||
        model.dry_run_receipt_id == "" {
        (@rabbita.none, model)
      } else {
        (
          submit_intent(
            dispatch,
            model.execute_url,
            model,
            receipt_id=active_receipt_id(model, "executed"),
          ),
          {
            ..model,
            executing: true,
            intent_status: "Executing bridge intent",
          },
        )
      }
    ExecutionRecorded(Ok(message)) =>
      (
        reviewed_status_or_snapshot(dispatch, model),
        {
          ..model,
          loading: active_task_message_id(model) is None,
          executing: false,
          walk_executed: true,
          intent_status: message.message,
        },
      )
    ExecutionRecorded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          executing: false,
          approval_id: "",
          dry_run_receipt_id: "",
          walk_evaluated: false,
          intent_status: "Execution not confirmed: \{error}",
        },
      )
    SubmitTaskMessage =>
      (
        submit_task_message(dispatch, model.task_message_url, model),
        {
          ..model,
          submitting_task_message: true,
          running_moonclaw_routine: false,
          task_message_status: "Asking Robo",
        },
      )
    TaskMessageSubmitted(Ok(result)) => {
      let auto_review = task_message_result_requires_review(result)
      let inline_loaded = result.inline_conversation is Some(_) ||
        result.inline_loop_proof is Some(_) ||
        result.inline_live_readiness is Some(_)
      let commands = if auto_review {
        if inline_loaded {
          [
            fetch_snapshot(dispatch, model.source_url),
            fetch_task_message_review(
              dispatch,
              task_message_detail_route(result.task_id),
            ),
          ]
        } else {
          [
            fetch_snapshot(dispatch, model.source_url),
            fetch_task_message_review(
              dispatch,
              task_message_detail_route(result.task_id),
            ),
            fetch_task_messages(dispatch, model.task_message_ledger_url),
            fetch_task_conversation(dispatch, model.task_conversation_url),
          ]
        }
      } else if inline_loaded {
        [
          fetch_snapshot(dispatch, model.source_url),
          fetch_task_messages(dispatch, model.task_message_ledger_url),
        ]
      } else {
        [
          fetch_snapshot(dispatch, model.source_url),
          fetch_task_messages(dispatch, model.task_message_ledger_url),
          fetch_task_conversation(dispatch, model.task_conversation_url),
        ]
      }
      (
        @rabbita.batch(commands),
        {
          ..model,
          loading: true,
          submitting_task_message: false,
          running_moonclaw_routine: false,
          loading_task_message_review: auto_review,
          loading_task_conversation: if result.inline_conversation is Some(_) {
            false
          } else {
            model.loading_task_conversation
          },
          task_message_status: result.message,
          task_conversation_status: match result.inline_conversation {
            Some(conversation) => conversation.message
            None => model.task_conversation_status
          },
          platform_loop_proof_status: match result.inline_loop_proof {
            Some(proof) =>
              "Loop proof \{proof.status}; \{proof.completed_count} / \{proof.total_count} checks; \{proof.percent}%"
            None => model.platform_loop_proof_status
          },
          moonrobo_live_readiness_status: match result.inline_live_readiness {
            Some(live) =>
              "Live readiness \{live.status}; next \{live.next_method} \{live.next_route}"
            None => model.moonrobo_live_readiness_status
          },
          task_message_review_status: if auto_review {
            "Opening submitted task-message review"
          } else {
            model.task_message_review_status
          },
          moonclaw_routine_status: if auto_review {
            model.moonclaw_routine_status
          } else {
            "Task accepted; agent work uses the installed MoonRobo adapter in MoonDesk / MoonFlow"
          },
          latest_task_message: Some(result),
          latest_task_conversation: match result.inline_conversation {
            Some(conversation) => Some(conversation)
            None => model.latest_task_conversation
          },
          latest_platform_loop_proof: match result.inline_loop_proof {
            Some(proof) => Some(proof)
            None => model.latest_platform_loop_proof
          },
          latest_moonrobo_live_readiness: match result.inline_live_readiness {
            Some(live) => Some(live)
            None => model.latest_moonrobo_live_readiness
          },
          focused_task_message_task_id: result.task_id,
        },
      )
    }
    TaskMessageSubmitted(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          submitting_task_message: false,
          running_moonclaw_routine: false,
          task_message_status: "Task message rejected: \{error}",
        },
      )
    RunTaskLoop =>
      (
        submit_robo_loop(dispatch, model.robo_loop_url, model),
        {
          ..model,
          submitting_task_message: true,
          task_message_status: "Running Robo loop",
          robo_session_status: "Running canonical Robo loop",
          platform_readiness_status: "Running bounded MoonRobo product loop",
        },
      )
    RoboSessionLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_robo_session: Some(result),
          robo_session_status: "Robo session \{result.status}; stage \{result.session.stage}; loops \{result.loop_count}; turns \{result.turn_count}",
        },
      )
    RoboSessionLoaded(Err(error)) =>
      (
        @rabbita.none,
        { ..model, robo_session_status: "Robo session rejected: \{error}", },
      )
    RoboLoopRan(Ok(result)) =>
      (
        @rabbita.batch([
          fetch_snapshot(dispatch, model.source_url),
          fetch_robo_session(dispatch, model.robo_session_url),
          fetch_robo_loop_history(dispatch, model.robo_loops_url),
          fetch_robo_turn_history(dispatch, model.robo_turns_url),
          fetch_task_messages(dispatch, model.task_message_ledger_url),
          fetch_task_conversation(dispatch, model.task_conversation_url),
          fetch_platform_readiness(dispatch, model.platform_readiness_url),
          fetch_platform_loop_proof(dispatch, model.platform_loop_proof_url),
          fetch_task_execution_proof(dispatch, model.task_executions_url),
          fetch_moongate_status(dispatch, model.moongate_url),
          fetch_platform_queue(dispatch, model.platform_queue_url),
        ]),
        {
          ..model,
          loading: true,
          submitting_task_message: false,
          task_message_status: result.message,
          robo_session_status: "Robo loop \{result.status}; next \{result.final_owner} \{result.final_route}",
          latest_robo_loop: Some(result),
          latest_robo_turn: result.turn,
          focused_task_message_task_id: match result.turn {
            Some(turn) => turn.task_id
            None => model.focused_task_message_task_id
          },
        },
      )
    RoboLoopRan(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          submitting_task_message: false,
          task_message_status: "Robo loop rejected: \{error}",
          robo_session_status: "Robo loop rejected: \{error}",
        },
      )
    RoboLoopHistoryLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_robo_loop_history: Some(result),
          robo_loop_history_status: result.message,
        },
      )
    RoboLoopHistoryLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          robo_loop_history_status: "Robo loop history rejected: \{error}",
        },
      )
    RoboTurnHistoryLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          latest_robo_turn_history: Some(result),
          robo_turn_history_status: result.message,
        },
      )
    RoboTurnHistoryLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          robo_turn_history_status: "Robo turn history rejected: \{error}",
        },
      )
    RefreshTaskMessages =>
      (
        @rabbita.batch([
          fetch_task_messages(dispatch, model.task_message_ledger_url),
          fetch_task_conversation(dispatch, model.task_conversation_url),
          fetch_robo_session(dispatch, model.robo_session_url),
          fetch_robo_loop_history(dispatch, model.robo_loops_url),
          fetch_robo_turn_history(dispatch, model.robo_turns_url),
        ]),
        {
          ..model,
          loading_task_messages: true,
          loading_task_conversation: true,
          task_message_ledger_status: "Loading task-message ledger",
          task_conversation_status: "Loading Robo conversation",
          robo_session_status: "Loading Robo session",
          robo_loop_history_status: "Loading Robo loop history",
          robo_turn_history_status: "Loading Robo turn history",
        },
      )
    TaskMessagesLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_task_messages: false,
          task_message_ledger_status: result.message,
          latest_task_message_ledger: Some(result),
        },
      )
    TaskMessagesLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_task_messages: false,
          task_message_ledger_status: "Task-message ledger rejected: \{error}",
        },
      )
    TaskConversationLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_task_conversation: false,
          task_conversation_status: result.message,
          latest_task_conversation: Some(result),
        },
      )
    TaskConversationLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          loading_task_conversation: false,
          task_conversation_status: "Robo conversation rejected: \{error}",
        },
      )
    RunObservation =>
      (
        submit_observation_run(dispatch, model.observe_run_url, model),
        {
          ..model,
          running_observation: true,
          observation_status: "Running observation pipeline",
        },
      )
    ObservationRunCompleted(Ok(result)) =>
      (
        fetch_snapshot(dispatch, model.source_url),
        {
          ..model,
          loading: true,
          running_observation: false,
          observation_status: result.message,
          latest_observation_run: Some(result),
        },
      )
    ObservationRunCompleted(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          running_observation: false,
          observation_status: "Observation run rejected: \{error}",
        },
      )
    RefreshMoonClawContext =>
      (
        fetch_moonclaw_context(dispatch, model.moonclaw_context_url),
        {
          ..model,
          refreshing_moonclaw_context: true,
          moonclaw_context_status: "Refreshing MoonClaw context",
        },
      )
    MoonClawContextLoaded(Ok(result)) =>
      (
        @rabbita.none,
        {
          ..model,
          refreshing_moonclaw_context: false,
          moonclaw_context_status: result.summary,
          latest_moonclaw_context: Some(result),
        },
      )
    MoonClawContextLoaded(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          refreshing_moonclaw_context: false,
          moonclaw_context_status: "MoonClaw context rejected: \{error}",
        },
      )
    RunMoonClawRoutine =>
      (
        @rabbita.none,
        {
          ..model,
          running_moonclaw_routine: false,
          moonclaw_routine_status: "Agent work requires the installed MoonRobo adapter in MoonDesk / MoonFlow",
        },
      )
    MoonClawRoutineRan(Ok(result)) =>
      (
        fetch_moonclaw_context(dispatch, model.moonclaw_context_url),
        {
          ..model,
          running_moonclaw_routine: false,
          refreshing_moonclaw_context: true,
          moonclaw_routine_status: result.message,
          latest_moonclaw_routine_run: Some(result),
        },
      )
    MoonClawRoutineRan(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          running_moonclaw_routine: false,
          moonclaw_routine_status: "MoonClaw routine rejected: \{error}",
        },
      )
    AcceptLatestReview =>
      match latest_review_id(model) {
        Some(review_id) =>
          (
            submit_review_resolution(dispatch, review_id, model),
            {
              ..model,
              resolving_review: true,
              moonclaw_context_status: "Accepting review \{review_id}",
            },
          )
        None =>
          (
            @rabbita.none,
            {
              ..model,
              moonclaw_context_status: "No review is selected for acceptance",
            },
          )
      }
    ReviewAccepted(Ok(result)) =>
      (
        fetch_moonclaw_context(dispatch, model.moonclaw_context_url),
        {
          ..model,
          resolving_review: false,
          moonclaw_context_status: result.message,
        },
      )
    ReviewAccepted(Err(error)) =>
      (
        @rabbita.none,
        {
          ..model,
          resolving_review: false,
          moonclaw_context_status: "Review acceptance rejected: \{error}",
        },
      )
    UpdateWalkX(value) =>
      (@rabbita.none, { ..reset_command(model), walk_x: value, })
    UpdateWalkYaw(value) =>
      (@rabbita.none, { ..reset_command(model), walk_yaw: value, })
    UpdateWalkDuration(value) =>
      (@rabbita.none, { ..reset_command(model), walk_duration_ms: value, })
    UpdateTaskMessage(value) =>
      (@rabbita.none, { ..model, task_message: value, })
    UpdateObservationTaskId(value) =>
      (@rabbita.none, { ..model, observation_task_id: value, })
    UpdateObservationFrameCount(value) =>
      (@rabbita.none, { ..model, observation_frame_count: value, })
    UpdateUrdfImportSource(value) =>
      (@rabbita.none, { ..model, urdf_import_source: value, })
    UpdateUrdfEditorCommand(value) =>
      (@rabbita.none, { ..model, urdf_editor_command: value, })
    UpdateUrdfEditorJointName(value) =>
      (@rabbita.none, { ..model, urdf_editor_joint_name: value, })
    UpdateUrdfEditorJointType(value) =>
      (@rabbita.none, { ..model, urdf_editor_joint_type: value, })
    UpdateUrdfEditorLinkName(value) =>
      (@rabbita.none, { ..model, urdf_editor_link_name: value, })
    UpdateUrdfEditorChildLinkName(value) =>
      (@rabbita.none, { ..model, urdf_editor_child_link_name: value, })
    UpdateUrdfEditorNewName(value) =>
      (@rabbita.none, { ..model, urdf_editor_new_name: value, })
    UpdateUrdfEditorVisualIndex(value) =>
      (@rabbita.none, { ..model, urdf_editor_visual_index: value, })
    UpdateUrdfEditorCollisionIndex(value) =>
      (@rabbita.none, { ..model, urdf_editor_collision_index: value, })
    UpdateUrdfEditorXyz(value) =>
      (@rabbita.none, { ..model, urdf_editor_xyz: value, })
    UpdateUrdfEditorRpy(value) =>
      (@rabbita.none, { ..model, urdf_editor_rpy: value, })
    UpdateUrdfEditorAxisXyz(value) =>
      (@rabbita.none, { ..model, urdf_editor_axis_xyz: value, })
    UpdateUrdfEditorLimitLower(value) =>
      (@rabbita.none, { ..model, urdf_editor_limit_lower: value, })
    UpdateUrdfEditorLimitUpper(value) =>
      (@rabbita.none, { ..model, urdf_editor_limit_upper: value, })
    UpdateUrdfEditorLimitEffort(value) =>
      (@rabbita.none, { ..model, urdf_editor_limit_effort: value, })
    UpdateUrdfEditorLimitVelocity(value) =>
      (@rabbita.none, { ..model, urdf_editor_limit_velocity: value, })
    UpdateUrdfEditorDynamicsDamping(value) =>
      (@rabbita.none, { ..model, urdf_editor_dynamics_damping: value, })
    UpdateUrdfEditorDynamicsFriction(value) =>
      (@rabbita.none, { ..model, urdf_editor_dynamics_friction: value, })
    UpdateUrdfEditorMimicJoint(value) =>
      (@rabbita.none, { ..model, urdf_editor_mimic_joint: value, })
    UpdateUrdfEditorMimicMultiplier(value) =>
      (@rabbita.none, { ..model, urdf_editor_mimic_multiplier: value, })
    UpdateUrdfEditorMimicOffset(value) =>
      (@rabbita.none, { ..model, urdf_editor_mimic_offset: value, })
    UpdateUrdfEditorCalibrationRising(value) =>
      (@rabbita.none, { ..model, urdf_editor_calibration_rising: value, })
    UpdateUrdfEditorCalibrationFalling(value) =>
      (@rabbita.none, { ..model, urdf_editor_calibration_falling: value, })
    UpdateUrdfEditorSafetySoftLower(value) =>
      (@rabbita.none, { ..model, urdf_editor_safety_soft_lower: value, })
    UpdateUrdfEditorSafetySoftUpper(value) =>
      (@rabbita.none, { ..model, urdf_editor_safety_soft_upper: value, })
    UpdateUrdfEditorSafetyKPosition(value) =>
      (@rabbita.none, { ..model, urdf_editor_safety_k_position: value, })
    UpdateUrdfEditorSafetyKVelocity(value) =>
      (@rabbita.none, { ..model, urdf_editor_safety_k_velocity: value, })
    UpdateUrdfEditorInertialMass(value) =>
      (@rabbita.none, { ..model, urdf_editor_inertial_mass: value, })
    UpdateUrdfEditorInertialIxx(value) =>
      (@rabbita.none, { ..model, urdf_editor_inertial_ixx: value, })
    UpdateUrdfEditorInertialIxy(value) =>
      (@rabbita.none, { ..model, urdf_editor_inertial_ixy: value, })
    UpdateUrdfEditorInertialIxz(value) =>
      (@rabbita.none, { ..model, urdf_editor_inertial_ixz: value, })
    UpdateUrdfEditorInertialIyy(value) =>
      (@rabbita.none, { ..model, urdf_editor_inertial_iyy: value, })
    UpdateUrdfEditorInertialIyz(value) =>
      (@rabbita.none, { ..model, urdf_editor_inertial_iyz: value, })
    UpdateUrdfEditorInertialIzz(value) =>
      (@rabbita.none, { ..model, urdf_editor_inertial_izz: value, })
    UpdateUrdfEditorMaterialColorRgba(value) =>
      (@rabbita.none, { ..model, urdf_editor_material_color_rgba: value, })
    UpdateUrdfEditorMaterialTexture(value) =>
      (@rabbita.none, { ..model, urdf_editor_material_texture: value, })
    UpdateUrdfEditorGeometryKind(value) =>
      (@rabbita.none, { ..model, urdf_editor_geometry_kind: value, })
    UpdateUrdfEditorMeshFilename(value) =>
      (@rabbita.none, { ..model, urdf_editor_mesh_filename: value, })
    UpdateUrdfEditorMeshScale(value) =>
      (@rabbita.none, { ..model, urdf_editor_mesh_scale: value, })
    UpdateUrdfEditorGeometrySize(value) =>
      (@rabbita.none, { ..model, urdf_editor_geometry_size: value, })
    UpdateUrdfEditorGeometryRadius(value) =>
      (@rabbita.none, { ..model, urdf_editor_geometry_radius: value, })
    UpdateUrdfEditorGeometryLength(value) =>
      (@rabbita.none, { ..model, urdf_editor_geometry_length: value, })
    UpdateUrdfEditorExtensionRawSource(value) =>
      (@rabbita.none, { ..model, urdf_editor_extension_raw_source: value, })
    UpdateUrdfEditorExtensionAttrName(value) =>
      (@rabbita.none, { ..model, urdf_editor_extension_attr_name: value, })
    UpdateUrdfEditorExtensionAttrValue(value) =>
      (@rabbita.none, { ..model, urdf_editor_extension_attr_value: value, })
    UpdateUrdfEditorTransmissionType(value) =>
      (@rabbita.none, { ..model, urdf_editor_transmission_type: value, })
    UpdateUrdfEditorTransmissionJoint(value) =>
      (@rabbita.none, { ..model, urdf_editor_transmission_joint: value, })
    UpdateUrdfEditorTransmissionActuator(value) =>
      (@rabbita.none, { ..model, urdf_editor_transmission_actuator: value, })
    UpdateUrdfEditorTransmissionMechanicalReduction(value) =>
      (
        @rabbita.none,
        { ..model, urdf_editor_transmission_mechanical_reduction: value, },
      )
    UpdateUrdfEditorPluginName(value) =>
      (@rabbita.none, { ..model, urdf_editor_plugin_name: value, })
    UpdateUrdfEditorPluginFilename(value) =>
      (@rabbita.none, { ..model, urdf_editor_plugin_filename: value, })
    UpdateUrdfEditorPluginParameterName(value) => {
      let parameters = if model.urdf_editor_plugin_parameters.is_empty() {
        [{ name: value, value: model.urdf_editor_plugin_parameter_value, }]
      } else {
        update_plugin_parameter_name(
          model.urdf_editor_plugin_parameters,
          0,
          value,
        )
      }
      (
        @rabbita.none,
        {
          ..model,
          urdf_editor_plugin_parameter_name: value,
          urdf_editor_plugin_parameters: parameters,
        },
      )
    }
    UpdateUrdfEditorPluginParameterValue(value) => {
      let parameters = if model.urdf_editor_plugin_parameters.is_empty() {
        [{ name: model.urdf_editor_plugin_parameter_name, value, }]
      } else {
        update_plugin_parameter_value(
          model.urdf_editor_plugin_parameters,
          0,
          value,
        )
      }
      (
        @rabbita.none,
        {
          ..model,
          urdf_editor_plugin_parameter_value: value,
          urdf_editor_plugin_parameters: parameters,
        },
      )
    }
    UpdateUrdfEditorPluginParameterNameAt(index, value) => {
      let parameters = update_plugin_parameter_name(
        model.urdf_editor_plugin_parameters,
        index,
        value,
      )
      (
        @rabbita.none,
        {
          ..model,
          urdf_editor_plugin_parameter_name: first_plugin_parameter_form_name(
            parameters,
          ),
          urdf_editor_plugin_parameter_value: first_plugin_parameter_form_value(
            parameters,
          ),
          urdf_editor_plugin_parameters: parameters,
        },
      )
    }
    UpdateUrdfEditorPluginParameterValueAt(index, value) => {
      let parameters = update_plugin_parameter_value(
        model.urdf_editor_plugin_parameters,
        index,
        value,
      )
      (
        @rabbita.none,
        {
          ..model,
          urdf_editor_plugin_parameter_name: first_plugin_parameter_form_name(
            parameters,
          ),
          urdf_editor_plugin_parameter_value: first_plugin_parameter_form_value(
            parameters,
          ),
          urdf_editor_plugin_parameters: parameters,
        },
      )
    }
    AddUrdfEditorPluginParameter => {
      let parameters = if model.urdf_editor_plugin_parameters.is_empty() {
        let single_parameters = plugin_parameters_from_single_fields(
          model.urdf_editor_plugin_parameter_name,
          model.urdf_editor_plugin_parameter_value,
        )
        if single_parameters.is_empty() {
          [{ name: "", value: "", }]
        } else {
          append_plugin_parameter(single_parameters)
        }
      } else {
        append_plugin_parameter(model.urdf_editor_plugin_parameters)
      }
      (
        @rabbita.none,
        {
          ..model,
          urdf_editor_plugin_parameter_name: first_plugin_parameter_form_name(
            parameters,
          ),
          urdf_editor_plugin_parameter_value: first_plugin_parameter_form_value(
            parameters,
          ),
          urdf_editor_plugin_parameters: parameters,
        },
      )
    }
    AddUrdfEditorPluginSchemaParameter(parameter_name) =>
      match active_plugin_schema(model) {
        Some(schema) =>
          match plugin_parameter_schema_for_name(schema, parameter_name) {
            Some(parameter_schema) => {
              let existing_parameters = if model.urdf_editor_plugin_parameters.is_empty() {
                plugin_parameters_from_single_fields(
                  model.urdf_editor_plugin_parameter_name,
                  model.urdf_editor_plugin_parameter_value,
                )
              } else {
                model.urdf_editor_plugin_parameters
              }
              let parameters = append_plugin_parameter_from_schema(
                existing_parameters, parameter_schema,
              )
              (
                @rabbita.none,
                {
                  ..model,
                  urdf_editor_plugin_parameter_name: first_plugin_parameter_form_name(
                    parameters,
                  ),
                  urdf_editor_plugin_parameter_value: first_plugin_parameter_form_value(
                    parameters,
                  ),
                  urdf_editor_plugin_parameters: parameters,
                },
              )
            }
            None => (@rabbita.none, model)
          }
        None => (@rabbita.none, model)
      }
    RemoveUrdfEditorPluginParameter(index) => {
      let parameters = remove_plugin_parameter(
        model.urdf_editor_plugin_parameters,
        index,
      )
      (
        @rabbita.none,
        {
          ..model,
          urdf_editor_plugin_parameter_name: first_plugin_parameter_form_name(
            parameters,
          ),
          urdf_editor_plugin_parameter_value: first_plugin_parameter_form_value(
            parameters,
          ),
          urdf_editor_plugin_parameters: parameters,
        },
      )
    }
    ApplyUrdfEditorPluginSchema(schema_id) =>
      match @urdf_editor.gazebo_plugin_schema(schema_id) {
        Some(schema) => {
          let parameters = plugin_parameters_from_schema(
            schema,
            model.urdf_editor_plugin_parameters,
          )
          (
            @rabbita.none,
            {
              ..model,
              urdf_editor_command: "update-gazebo-plugin",
              urdf_editor_plugin_name: schema.plugin_name,
              urdf_editor_plugin_filename: schema.plugin_filename,
              urdf_editor_plugin_parameter_name: first_plugin_parameter_form_name(
                parameters,
              ),
              urdf_editor_plugin_parameter_value: first_plugin_parameter_form_value(
                parameters,
              ),
              urdf_editor_plugin_parameters: parameters,
            },
          )
        }
        None => (@rabbita.none, model)
      }
    UrdfEditorTransformCommitted(commit) =>
      match model.latest_urdf_editor_document {
        Some(_) => {
          let next_model = {
            ..model,
            submitting_urdf_editor_edit: true,
            urdf_editor_status: "Previewing URDF transform \{commit.selected_node_id}",
            urdf_editor_command: commit.command,
            urdf_editor_selected_node_id: commit.selected_node_id,
            urdf_editor_link_name: commit.link_name,
            urdf_editor_joint_name: commit.joint_name,
            urdf_editor_visual_index: commit.visual_index,
            urdf_editor_collision_index: commit.collision_index,
            urdf_editor_xyz: commit.xyz,
            urdf_editor_rpy: commit.rpy,
          }
          (
            submit_urdf_editor_edit(
              dispatch,
              model.urdf_editor_edit_url,
              next_model,
              save=false,
            ),
            next_model,
          )
        }
        None =>
          (
            @rabbita.none,
            {
              ..model,
              urdf_editor_status: "Load a URDF editor document before applying transform controls",
            },
          )
      }
    SelectUrdfEditorNode(node_id) =>
      match model.latest_urdf_editor_document {
        Some(result) => {
          let selected_session = @urdf_editor.select_session_component(
            match model.urdf_editor_session {
              Some(session) => session
              None => result.session
            },
            node_id,
          )
          let selected_result = urdf_editor_result_with_session(
            result, selected_session,
          )
          (
            notify_urdf_mesh_viewer_selection(selected_session.selected_node_id),
            select_urdf_editor_node(
              {
                ..model,
                latest_urdf_editor_document: Some(selected_result),
                urdf_editor_session: Some(selected_session),
              },
              selected_result.document,
              selected_session.selected_node_id,
            ),
          )
        }
        None =>
          (
            notify_urdf_mesh_viewer_selection(node_id),
            { ..model, urdf_editor_selected_node_id: node_id, },
          )
      }
  }
}

///|
fn status_tone(status : String) -> String {
  match status {
    "ok"
    | "ready"
    | "fresh"
    | "ready-for-execution"
    | "launchable"
    | "healthy"
    | "proposal-only"
    | "Observe"
    | "evaluate-policy"
    | "clear"
    | "bridge-ready"
    | "completed" => "ok"
    "needs-evaluation"
    | "needs-dry-run"
    | "needs-approval"
    | "ready-to-dispatch"
    | "dry-run-required"
    | "waiting-for-dry-run"
    | "approval-required"
    | "waiting-for-approval"
    | "stale"
    | "missing-command"
    | "degraded"
    | "diagnostic"
    | "requires-dry-run"
    | "requires-approval"
    | "ReviewEvidence"
    | "start-runtime"
    | "connect-bridge"
    | "review-evidence"
    | "annotate-replay"
    | "repair-dataset"
    | "dry-run-policy-proposal"
    | "approve-policy-proposal"
    | "collector-ready"
    | "command-intent-review"
    | "maintenance-review" => "warning"
    "runtime-required"
    | "runtime-unhealthy"
    | "blocked"
    | "blocked-quality"
    | "blocked-safety"
    | "error"
    | "not-ready"
    | "attention"
    | "Hold"
    | "repair-policy-quality"
    | "review-policy-safety" => "danger"
    _ => "neutral"
  }
}

///|
fn ready_label(ready : Bool) -> String {
  if ready {
    "ready"
  } else {
    "not-ready"
  }
}

///|
fn read_only_label(read_only : Bool) -> String {
  if read_only {
    "read-only"
  } else {
    "control"
  }
}

///|
fn freshness_label(stale : Bool) -> String {
  if stale {
    "Telemetry stale"
  } else {
    "Telemetry fresh"
  }
}

///|
fn optional_int_label(value : Int32?) -> String {
  match value {
    Some(v) => "\{v}"
    None => "-"
  }
}

///|
fn receipt_id_label(receipt : @cockpit.CockpitReceiptSummary?) -> String {
  match receipt {
    Some(value) => value.receipt_id
    None => "No receipt"
  }
}

///|
fn receipt_status_label(receipt : @cockpit.CockpitReceiptSummary?) -> String {
  match receipt {
    Some(value) => value.status
    None => "-"
  }
}

///|
fn receipt_capability_label(
  receipt : @cockpit.CockpitReceiptSummary?,
) -> String {
  match receipt {
    Some(value) => value.capability
    None => "-"
  }
}

///|
fn receipt_started_label(receipt : @cockpit.CockpitReceiptSummary?) -> String {
  match receipt {
    Some(value) => "\{value.started_at_ms}"
    None => "-"
  }
}

///|
fn receipt_bridge_error_label(
  receipt : @cockpit.CockpitReceiptSummary?,
) -> String {
  match receipt {
    Some({ bridge_error: Some(value), .. }) => value
    _ => "-"
  }
}

///|
fn loading_label(model : AppModel) -> String {
  if model.loading {
    "loading"
  } else {
    "loaded"
  }
}

///|
fn evaluate_button_label(model : AppModel) -> String {
  if model.evaluating {
    "Evaluating..."
  } else {
    "Evaluate Walk"
  }
}

///|
fn dry_run_button_label(model : AppModel) -> String {
  if model.collecting_dry_run {
    "Collecting..."
  } else {
    "Collect Dry Run"
  }
}

///|
fn approval_button_label(model : AppModel) -> String {
  if model.approving {
    "Approving..."
  } else {
    "Approve"
  }
}

///|
fn execute_button_label(model : AppModel) -> String {
  if model.executing {
    "Executing..."
  } else {
    "Execute"
  }
}

///|
fn observation_button_label(model : AppModel) -> String {
  if model.running_observation {
    "Running..."
  } else {
    "Run Observation"
  }
}

///|
fn moonclaw_context_button_label(model : AppModel) -> String {
  if model.refreshing_moonclaw_context {
    "Refreshing..."
  } else {
    "Refresh Context"
  }
}

///|
fn latest_review_id(model : AppModel) -> String? {
  match model.latest_moonclaw_context {
    Some(value) if value.latest_review_id != "-" => Some(value.latest_review_id)
    _ => None
  }
}

///|
fn can_accept_latest_review(model : AppModel) -> Bool {
  latest_review_id(model) is Some(_)
}

///|
fn accept_review_button_label(model : AppModel) -> String {
  if model.resolving_review {
    "Accepting..."
  } else {
    "Accept Review"
  }
}

///|
fn is_task_message_review_kind(kind : String) -> Bool {
  kind == "review-command-message" || kind == "review-maintenance-message"
}

///|
fn task_message_review_route(model : AppModel) -> String? {
  if model.platform_queue.items.is_empty() {
    None
  } else {
    let item = model.platform_queue.items[0]
    if is_task_message_review_kind(item.kind) {
      Some(item.target_path)
    } else {
      None
    }
  }
}

///|
fn can_open_task_message_review(model : AppModel) -> Bool {
  task_message_review_route(model) is Some(_)
}

///|
fn can_evaluate_reviewed_intent(model : AppModel) -> Bool {
  match model.latest_task_message_review {
    Some({ intent_draft: Some(_), .. }) => true
    _ => false
  }
}

///|
fn task_message_waits_on_runtime(status : TaskMessageStatusResult) -> Bool {
  status.stage == "runtime-required" || status.stage == "runtime-unhealthy"
}

///|
fn task_message_result_requires_review(result : TaskMessageResult) -> Bool {
  result.requires_review == "true"
}

///|
fn runtime_health_task_status_command(
  dispatch : (Msg) -> @rabbita.Cmd,
  model : AppModel,
  health : RuntimeHealthResult,
) -> @rabbita.Cmd {
  match model.latest_task_message_status {
    Some(status) =>
      if task_message_waits_on_runtime(status) &&
        (health.status == "healthy" || health.status == "bridge-unhealthy") {
        fetch_task_message_status(
          dispatch,
          task_message_status_route(status.task_id),
        )
      } else {
        @rabbita.none
      }
    _ => @rabbita.none
  }
}

///|
fn reviewed_dispatch_allowed(
  model : AppModel,
  status : TaskMessageStatusResult,
) -> Bool {
  operator_block(model) is None &&
  model.robot_context == "workspace" &&
  !model.executing &&
  status.stage == "ready-to-dispatch" &&
  model.latest_task_message_review is Some({ intent_draft: Some(draft), .. }) &&
  draft.robot_id == model.snapshot.robot.robot_id &&
  status.evaluated == "true" &&
  status.dry_run_collected == "true" &&
  status.approved == "true" &&
  status.executed == "false" &&
  status.next_route == task_message_action_route(status.task_id, "execute")
}

///|
fn task_message_stage_is_continuable(stage : String) -> Bool {
  match stage {
    "needs-evaluation"
    | "needs-dry-run"
    | "needs-approval"
    | "runtime-required"
    | "runtime-unhealthy"
    | "ready-to-dispatch" => true
    _ => false
  }
}

///|
fn clear_pending_task_message(model : AppModel) -> AppModel {
  { ..model, pending_task_message_task_id: "", pending_task_message_stage: "", }
}

///|
fn task_message_continue_button_label(
  model : AppModel,
  task_id : String,
  stage : String,
) -> String {
  if model.pending_task_message_stage == stage &&
    model.pending_task_message_task_id == task_id {
    "Continuing..."
  } else {
    match stage {
      "needs-evaluation" => "Evaluate"
      "needs-dry-run" => "Dry Run"
      "needs-approval" => "Approve"
      "runtime-required" => "Start Runtime"
      "runtime-unhealthy" => "Check Runtime"
      "ready-to-dispatch" => "Execute"
      _ => "Continue"
    }
  }
}

///|
fn continue_task_message_step(
  dispatch : (Msg) -> @rabbita.Cmd,
  model : AppModel,
  status : TaskMessageStatusResult,
) -> (@rabbita.Cmd, AppModel) {
  let cleared = clear_pending_task_message(model)
  guard model.robot_context == "workspace" &&
    status.stage == model.pending_task_message_stage &&
    (
      status.stage != "ready-to-dispatch" ||
      reviewed_dispatch_allowed(model, status)
    ) else {
    return (
      @rabbita.none,
      {
        ..cleared,
        task_message_review_status: "Task state changed or blocked. Review the current evidence.",
      },
    )
  }
  match (status.stage, model.latest_task_message_review) {
    ("runtime-required", _) =>
      (
        submit_runtime_start(dispatch, model.runtime_supervisor_start_url),
        {
          ..cleared,
          starting_runtime: true,
          runtime_launch_status: "Starting runtime for reviewed task",
        },
      )
    ("runtime-unhealthy", _) =>
      (
        fetch_runtime_health(dispatch, model.runtime_health_url),
        {
          ..cleared,
          runtime_health_status: "Refreshing runtime health for reviewed task",
        },
      )
    (_, Some({ task_id, intent_draft: Some(draft), .. })) if task_id ==
      status.task_id => {
      let active_model = {
        ..reset_command(cleared),
        active_reviewed_intent: Some(draft),
      }
      match status.stage {
        "needs-evaluation" =>
          (
            submit_intent(
              dispatch,
              task_message_evaluate_route(status.task_id),
              active_model,
              receipt_id=draft.receipt_id,
            ),
            {
              ..active_model,
              evaluating: true,
              intent_status: "Evaluating reviewed task intent",
            },
          )
        "needs-dry-run" =>
          (
            submit_intent(
              dispatch,
              task_message_action_route(status.task_id, "dry-run"),
              active_model,
              receipt_id=active_receipt_id(active_model, "dry-run"),
            ),
            {
              ..active_model,
              collecting_dry_run: true,
              intent_status: "Collecting reviewed task dry-run evidence",
            },
          )
        "needs-approval" =>
          (
            submit_intent(
              dispatch,
              task_message_action_route(status.task_id, "approve"),
              active_model,
              receipt_id=active_receipt_id(active_model, "approval"),
            ),
            {
              ..active_model,
              approving: true,
              intent_status: "Recording reviewed task approval",
            },
          )
        "ready-to-dispatch" =>
          (
            submit_intent(
              dispatch,
              task_message_action_route(status.task_id, "execute"),
              active_model,
              receipt_id=active_receipt_id(active_model, "executed"),
            ),
            {
              ..active_model,
              executing: true,
              intent_status: "Dispatching reviewed task through healthy runtime",
            },
          )
        _ =>
          (
            @rabbita.none,
            {
              ..active_model,
              task_message_review_status: "Task message \{status.task_id} has no runnable next step",
            },
          )
      }
    }
    _ =>
      (
        @rabbita.none,
        {
          ..cleared,
          task_message_review_status: "Task message \{status.task_id} does not include a runnable intent draft",
        },
      )
  }
}

///|
fn task_message_review_button_label(model : AppModel) -> String {
  if model.loading_task_message_review {
    "Opening..."
  } else {
    "Open Task Review"
  }
}

///|
fn evaluate_reviewed_intent_button_label(model : AppModel) -> String {
  if model.evaluating && model.active_reviewed_intent is Some(_) {
    "Evaluating..."
  } else {
    "Evaluate Reviewed Intent"
  }
}

///|
fn active_receipt_id(model : AppModel, suffix : String) -> String {
  match model.active_reviewed_intent {
    Some(draft) => "receipt-\{draft.intent_id}-\{suffix}"
    None => "receipt-cockpit-walk-\{suffix}"
  }
}

///|
fn task_message_evaluate_route(task_id : String) -> String {
  "/api/moonbook/task-messages/\{task_id}/evaluate"
}

///|
fn task_message_detail_route(task_id : String) -> String {
  "/api/moonbook/task-messages/\{task_id}"
}

///|
fn task_message_status_route(task_id : String) -> String {
  "/api/moonbook/task-messages/\{task_id}/status"
}

///|
fn active_task_message_id(model : AppModel) -> String? {
  match (model.active_reviewed_intent, model.latest_task_message_review) {
    (Some(_), Some(review)) => Some(review.task_id)
    _ => None
  }
}

///|
fn reviewed_status_or_snapshot(
  dispatch : (Msg) -> @rabbita.Cmd,
  model : AppModel,
) -> @rabbita.Cmd {
  match active_task_message_id(model) {
    Some(task_id) =>
      fetch_task_message_status(dispatch, task_message_status_route(task_id))
    None => fetch_snapshot(dispatch, model.source_url)
  }
}

///|
fn task_message_action_route(task_id : String, action : String) -> String {
  let route_action = if action == "execute" {
    "execute-sidecar"
  } else {
    action
  }
  "/api/moonbook/task-messages/\{task_id}/\{route_action}"
}

///|
fn read_workspace_evidence(
  dispatch : (Msg) -> @rabbita.Cmd,
  model : AppModel,
) -> @rabbita.Cmd {
  @rabbita.batch([
    fetch_moongate_status(dispatch, model.moongate_url),
    fetch_platform_readiness(dispatch, model.platform_readiness_url),
    fetch_moonrobo_live_readiness(dispatch, model.moonrobo_live_readiness_url),
    fetch_platform_loop_proof(dispatch, model.platform_loop_proof_url),
    fetch_platform_proof_sessions(dispatch, model.platform_proof_sessions_url),
    fetch_live_closure(dispatch, model.live_closure_url),
    fetch_live_exercises(dispatch, model.live_exercises_url),
    fetch_task_execution_proof(dispatch, model.task_executions_url),
    fetch_robo_session(dispatch, model.robo_session_url),
    fetch_robo_loop_history(dispatch, model.robo_loops_url),
    fetch_robo_turn_history(dispatch, model.robo_turns_url),
    fetch_urdf_editor_document(dispatch, model.urdf_editor_document_url),
    fetch_urdf_editor_history(dispatch, model.urdf_editor_history_url),
  ])
}

///|
// A pending evaluation, dry run or approval belongs to one draft. Its late
// reply must never restore evidence after edits or a switch of robot or task.
fn reset_command(model : AppModel) -> AppModel {
  {
    ..clear_pending_task_message(model),
    command_revision: model.command_revision + 1,
    active_reviewed_intent: None,
    walk_evaluated: false,
    walk_executed: false,
    evaluating: false,
    collecting_dry_run: false,
    approving: false,
    dry_run_receipt_id: "",
    approval_id: "",
    intent_status: "No command submitted",
  }
}
