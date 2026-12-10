CREATE INDEX transcription_user_report_idx
    ON transcription (fully_transcribed_by, id) INCLUDE (date_fully_transcribed);

CREATE INDEX viewed_task_user_last_view_idx
    ON viewed_task (user_id, last_view);
