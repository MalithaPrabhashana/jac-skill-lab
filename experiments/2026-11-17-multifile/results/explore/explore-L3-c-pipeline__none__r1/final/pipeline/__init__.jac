"""Public entry point for the pipeline package.

Importing this package pulls in every stage module (so each one registers
itself) and re-exports the runner and the shared Context type.
"""

import pipeline.stages.tokenize;
import pipeline.stages.filter;
import pipeline.stages.stats;

import from pipeline.context { Context }
import from pipeline.runner { run_pipeline }
