{{/*
Expand the name of the chart.
*/}}
{{- define "mon.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "mon.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "mon.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common labels
*/}}
{{- define "mon.labels" -}}
app.kubernetes.io/name: {{ include "mon.name" . }}
helm.sh/chart: {{ include "mon.chart" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "objNames.vmCluster" -}}
vm-cluster-{{ .Values.general.stackName }}
{{- end -}}

{{- define "objNames.vmAgent" -}}
vm-agent-{{ .Values.general.stackName }}
{{- end -}}

{{- define "common.vmAgentMetricsPushURL" -}}
http://vmagent-{{ include "objNames.vmAgent" . }}:8429/api/v1/import/prometheus
{{- end -}}

{{- define "objNames.vmAuth" -}}
vm-auth-{{ .Values.general.stackName }}
{{- end -}}

{{- define "common.vmAuthPath" -}}
http://vmauth-{{ include "objNames.vmAuth" . }}:8427
{{- end -}}

{{- define "objNames.vmAlert" -}}
vm-alert-{{ .Values.general.stackName }}
{{- end -}}

{{- define "objNames.vmAlertMgr" -}}
vm-alertmgr-{{ .Values.general.stackName }}
{{- end -}}

{{- define "objNames.vl" -}}
{{ .Values.general.stackName }}
{{- end -}}

{{- define "objNames.s3AccessSecret" -}}
s3-access-secr-{{ .Values.general.stackName }}
{{- end -}}

{{- define "objNames.cpYcScrape" -}}
cp-yc-scrape-{{ .Values.general.stackName }}
{{- end -}}

{{- define "objNames.cpS3Backups" -}}
cp-s3-backups-{{ .Values.general.stackName }}
{{- end -}}


{{- define "common.vlBackupShortPath" -}}
vl-backups
{{- end -}}

{{- define "common.vlBackupPath" -}}
{{ .Values.general.stackName }}-vm-backup/{{ include "common.vlBackupShortPath" . }}
{{- end -}}

{{- define "common.vmBackupShortPath" -}}
vm-backups/daily
{{- end -}}

{{- define "common.vmBackupPath" -}}
{{ .Values.general.stackName }}-vm-backup/{{ include "common.vmBackupShortPath" . }}/vm${REPLICA_INDEX}/${BCP_DATE}
{{- end -}}

{{- define "common.vmBackupPathLatest" -}}
{{ .Values.general.stackName }}-vm-backup/vm-backups/latest-vm${REPLICA_INDEX}
{{- end -}}

{{- define "common.s3.envVars" -}}
- name: AWS_ACCESS_KEY_ID
  valueFrom:
    secretKeyRef:
      key: attribute.access_key
      name: {{ include "objNames.cpS3Backups" . }}
- name: AWS_SECRET_ACCESS_KEY
  valueFrom:
    secretKeyRef:
      key: attribute.secret_key
      name: {{ include "objNames.cpS3Backups" . }}
- name: AWS_DEFAULT_REGION
  value: {{ .Values.backups.s3.defaultRegion }}
- name: RCLONE_CONFIG_S3_TYPE
  value: s3
{{- end -}}