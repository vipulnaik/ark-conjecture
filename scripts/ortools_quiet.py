"""ortools_quiet.py -- import after OR-Tools to silence its deprecation warnings.

Some OR-Tools versions warn on every call to a CamelCase method (NewBoolVar, Add, ...) and then call
warnings.simplefilter("default", DeprecationWarning), which re-enables the warning and resets the
once-per-location registry. So the warning prints on every call, and a long CP-SAT build writes
gigabytes of it to stderr. warnings.filterwarnings cannot stop this, since the next call undoes it.
This replaces cp_model's own reference to the warnings module by a no-op, which works whether or not
the installed version has the enable_warnings switch. It touches only cp_model's warnings.

The scripts use the current snake_case API, so nothing should trigger the warning any more. To check that,
set ORTOOLS_STRICT=1: every deprecated call then raises instead of being silenced."""
import os, types
from ortools.sat.python import cp_model as _cp_model
if hasattr(_cp_model, 'enable_warnings'):
    _cp_model.enable_warnings = False
def _strict(msg, *a, **k): raise RuntimeError(f'deprecated OR-Tools call: {msg}')
if os.environ.get('ORTOOLS_STRICT'):
    _cp_model.enable_warnings = True
    _cp_model.warnings = types.SimpleNamespace(warn=_strict, simplefilter=lambda *a, **k: None)
else:
    _cp_model.warnings = types.SimpleNamespace(warn=lambda *a, **k: None, simplefilter=lambda *a, **k: None)
