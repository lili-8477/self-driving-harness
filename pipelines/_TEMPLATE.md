# Pipeline template — <pipeline-name>

Copy this file to `pipelines/<your_pipeline>.md`, fill in steps + gates,
then reference it from `progress.md`'s `## Pipeline` section.

## Plan
- ☐ <step1_id>            short description; key params (e.g. n_clusters=10, k=30)
- ☐ <step2_id>            ...
- ☐ <step3_id>            ...

## Gates
<step1_id>:    <machine-checkable assertion> (e.g. `results/<step1>/output.csv exists; n_rows >= 1000; col 'label' present`)
<step2_id>:    ...
<step3_id>:    ...

## Defaults
- key=value (assumption that holds unless ## Decisions overrides it)
- key=value
