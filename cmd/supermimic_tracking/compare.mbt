///|
fn metric_errors(metrics : Map[String, Json]) -> Map[String, Double] raise {
  let result = Map([])
  for
    name in [
      "joint_rmse_rad", "root_position_rmse_m", "root_orientation_rmse_rad",
    ] {
    guard metrics.get(name) is Some(Number(value, ..)) &&
      value >= 0.0 &&
      !value.is_inf() else {
      fail("invalid pose RMSE: " + name)
    }
    result[name] = value
  }
  result
}

///|
fn compare_tracking_reports(stock : Json, candidate : Json) -> Json raise {
  guard stock
    is {
      "sample_boundary": String(boundary),
      "per_clip": Array(stock_rows),
      ..
    } &&
    candidate
    is {
      "format": "moonrobo.supermimic-full-clip-evaluation.v1",
      "benchmark_complete": true,
      "strict_tracking": { "sample_boundary": String(candidate_boundary), .. },
      "per_clip": Array(candidate_rows),
      ..
    } &&
    boundary == candidate_boundary &&
    !stock_rows.is_empty() else {
    fail(
      "compare complete evaluations with the same pre-action sample boundary",
    )
  }
  let indexed : Map[String, Json] = Map([])
  for row in candidate_rows {
    guard row is { "clip_id": String(id), .. } && !indexed.contains(id) else {
      fail("invalid or duplicate candidate clip ID")
    }
    indexed[id] = row
  }
  guard indexed.length() == stock_rows.length() else {
    fail("reference and candidate clip cohorts differ")
  }
  let rows = stock_rows.map(row => {
    guard row
      is {
        "clip_id": String(id),
        "expected_steps": Number(expected, ..),
        "executed_steps": Number(stock_steps, ..),
        "rmse": Object(stock_metrics),
        ..
      } &&
      indexed.get(id)
      is Some(
        {
          "expected_steps": Number(actual_expected, ..),
          "executed_steps": Number(candidate_steps, ..),
          "strict_tracking": { "rmse": Object(candidate_metrics), .. },
          ..
        },
      ) &&
      expected == actual_expected &&
      candidate_steps > 0.0 &&
      candidate_steps <= expected &&
      candidate_steps == candidate_steps.to_int().to_double() else {
      fail("reference and candidate clip identity or horizon differs")
    }
    let left = metric_errors(stock_metrics)
    let right = metric_errors(candidate_metrics)
    let delta = if stock_steps == candidate_steps {
      let result = Map([])
      for name, value in left {
        result[name] = right[name] - value
      }
      Json(result)
    } else {
      Json::null()
    }
    (
      {
        "clip_id": Json(id),
        "expected_steps": Json(expected),
        "stock_steps": Json(stock_steps),
        "moonrobo_steps": Json(candidate_steps),
        "stock_rmse": Json(left),
        "moonrobo_rmse": Json(right),
        "moonrobo_minus_stock_rmse": delta,
      } : Json)
  })
  {
    "format": "moonrobo.stock-vs-native-supermimic-tracking.v1",
    "sample_boundary": Json(boundary),
    "per_clip": Json(rows),
  }
}
