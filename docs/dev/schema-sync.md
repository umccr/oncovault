# Raw vault schema sync

The `_schema.yml` files under `models/dcl/raw_vault/<tool>/` are generated from the
TidyWigits schema translator in [umccr/oncoglue](https://github.com/umccr/oncoglue). Do not edit
them by hand.

1. Clone `oncoglue` next to this repo (`../oncoglue`).
2. Check `TRANSLATOR_VERSION` in the [Makefile](../../Makefile) points to the schema version
   you want.
3. Regenerate one tool, or all of them (needs `yq`):

   ```
   make up-schema-amber
   make up-schema-all
   ```

4. Review the diff, then update the satellite and mart models to match.

To add a new tool, add a `<TOOL>_SCHEMA` variable and `up-schema-<tool>` target following the
existing ones, and list it under `up-schema-all`.
