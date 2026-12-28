-- Cloud credential user/team assignment, and cloud storage is_system + team share.
-- Safe to run more than once.

ALTER TABLE public.cloud_connection_credential
    ADD COLUMN IF NOT EXISTS team_id UUID REFERENCES public.team(id) ON DELETE SET NULL;

ALTER TABLE public.cloud_connection_setting
    ADD COLUMN IF NOT EXISTS is_system BOOLEAN NOT NULL DEFAULT FALSE;

CREATE TABLE IF NOT EXISTS public.cloud_connection_setting_team (
    cloud_connection_setting_id UUID NOT NULL
        REFERENCES public.cloud_connection_setting(id) ON DELETE CASCADE,
    team_id UUID NOT NULL
        REFERENCES public.team(id) ON DELETE RESTRICT,
    created_by UUID NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT timezone('UTC', now()),
    updated_by UUID NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT timezone('UTC', now()),
    PRIMARY KEY (cloud_connection_setting_id, team_id)
);
