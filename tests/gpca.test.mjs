import assert from 'node:assert/strict';
import { execFileSync, execSync } from 'node:child_process';
import { cpSync, existsSync, mkdtempSync, readdirSync, readFileSync, realpathSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { basename, dirname, join, relative, resolve } from 'node:path';
import { describe, it, before } from 'node:test';
import { fileURLToPath } from 'node:url';
import {
    DiagramKind, ContextSide, RECOMMENDED_COMPILER,
    buildEffectiveScope,
    deriveModelViews,
    isPackageInScope,
    isViewKind,
    loadProjectModel,
    resolveEffectiveMethodology,
    validateViews,
} from '@memoarchitect/tools';

const REPO_ROOT = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const MODEL_DIR = join(REPO_ROOT, 'model');
const COMPILER = process.env.MEMO_TEST_COMPILER ?? process.env.MEMO_TOOLCHAIN_COMPILER ?? RECOMMENDED_COMPILER;

function collectSysmlFiles(dir) {
    const files = [];
    if (!existsSync(dir)) return files;
    for (const entry of readdirSync(dir, { withFileTypes: true })) {
        const full = join(dir, entry.name);
        if (entry.isDirectory()) {
            files.push(...collectSysmlFiles(full));
        } else if (entry.name.endsWith('.sysml')) {
            files.push(full);
        }
    }
    return files;
}

function copyProjectToScratch(prefix) {
    const scratch = realpathSync(mkdtempSync(join(tmpdir(), prefix)));
    cpSync(REPO_ROOT, scratch, {
        recursive: true,
        filter: src => !['.git', '.memo', '.venv', 'node_modules', '_site', 'output', 'memo.user.yaml'].includes(basename(src)),
    });
    return scratch;
}

describe('GPCA model layout conformance (C6)', () => {
    it('organizes model sources under catalog, samples, or views with no loose root .sysml files', () => {
        const rootModelFiles = readdirSync(MODEL_DIR, { withFileTypes: true })
            .filter(entry => entry.isFile() && entry.name.endsWith('.sysml'))
            .map(entry => entry.name);
        const catalogDir = join(MODEL_DIR, 'catalog');
        const catalogFiles = existsSync(catalogDir)
            ? readdirSync(catalogDir).filter(name => name.endsWith('.sysml'))
            : [];

        assert.deepEqual(rootModelFiles, []);
        assert.ok(catalogFiles.length > 0, 'model/catalog must contain .sysml files');
    });
});

describe('GPCA compiled model, methodology, and views', () => {
    let project;

    before(async () => {
        const scratch = copyProjectToScratch('memo-gpca-compile-');
        try {
            project = await loadProjectModel({
                projectRoot: scratch,
                config: { modelName: 'gpca-pump', toolchain: { compiler: COMPILER } },
                cache: false,
            });
        } finally {
            rmSync(scratch, { recursive: true, force: true });
        }
    });

    it('compiles with the expected elements and relationships', () => {
        assert.ok(project.model.elements.size > 500, `expected >500 elements, got ${project.model.elements.size}`);
        assert.ok(project.model.relationships.length > 800, `expected >800 relationships, got ${project.model.relationships.length}`);
    });

    it('selects standards and viewpoints by reference', () => {
        const gpca = [...(project.resolution?.methodologies.values() ?? [])]
            .find(m => m.includedStandards.length > 0);
        assert.ok(gpca, 'GPCA methodology must declare includedStandards');
        assert.deepEqual(
            gpca.includedStandards.map(s => s.split('::').pop()),
            ['iso14971', 'iec62304', 'iec62366_1', 'iec60601_1', 'iec60601_1_2', 'iec60812', 'cfr21Part820', 'iso13485'],
        );
        assert.deepEqual(
            gpca.includedViewpoints.map(v => v.split('::').pop()),
            ['contextViewpoint', 'logicalArchitectureViewpoint', 'riskViewpoint'],
        );
    });

    it('narrows methodology scope by public imports', () => {
        const effective = resolveEffectiveMethodology(
            project.resolution.binding,
            project.resolution.methodologies,
            project.resolution.publicImports,
        );
        assert.deepEqual(effective.diagnostics, []);
        const scope = buildEffectiveScope(effective);
        assert.equal(scope.mode, 'explicit');
        for (const selected of [
            'memo_architecture_implementation_software_interfaces',
            'memo_architecture_operational_context_actors',
            'memo_architecture_implementation_hardware_sensing',
            'memo_assurance_safety_risk',
            'memo_rules_closure',
        ]) {
            assert.equal(isPackageInScope(scope, selected), true, `expected ${selected} in scope`);
        }
        for (const excluded of [
            'memo_assurance_cybersecurity',
            'memo_assurance_safety_risk_analysis',
            'memo_rules_coverage',
            'memo_rules_lifecycle',
            'memo_examples_gpca_pump_methodology_gpca_profiles',
        ]) {
            assert.equal(isPackageInScope(scope, excluded), false, `expected ${excluded} out of scope`);
        }
    });

    it('resolves every GPCA view to one of the 8 spec view kinds with no warnings (KK-1..KK-8)', () => {
        const { diagrams } = deriveModelViews(project.model, project.registries?.kindRegistry);
        assert.ok(diagrams.length > 0);
        for (const d of diagrams) {
            assert.ok(d.viewKind, `GPCA view "${d.name}" must resolve to a spec view kind`);
            assert.equal(isViewKind(d.viewKind), true, `"${d.viewKind}" is not a spec view kind`);
        }
        assert.deepEqual(validateViews(project.model, project.registries.kindRegistry, project.registries.relationshipRegistry), []);

        const decomp = diagrams.find(d => d.name === 'GPCA_SystemDecompositionView');
        assert.ok(decomp);
        assert.equal(decomp.viewKind, 'general');
        assert.equal(decomp.properties?.layoutHint, 'containment');
        assert.ok(decomp.relationshipTypes.includes('Composes'));

        const interconnect = diagrams.find(d => d.name === 'GPCA_DeviceInterconnectView');
        assert.ok(interconnect);
        assert.equal(interconnect.viewKind, 'interconnection');
        assert.equal(interconnect.diagramType, 'ibd');
        for (const rel of ['flow', 'bind', 'Composes']) {
            assert.ok(interconnect.relationshipTypes.includes(rel), `interconnect missing ${rel}`);
        }

        const actionFlow = diagrams.find(d => d.name === 'GPCA_InfusionDeliveryActionFlowView');
        assert.ok(actionFlow);
        assert.equal(actionFlow.viewKind, 'actionflow');
        assert.equal(actionFlow.diagramType, 'ffd');
        assert.equal(actionFlow.diagramKind, DiagramKind.Activity);
        assert.equal(diagrams.find(d => d.diagramType === 'seq')?.diagramKind, DiagramKind.Sequence);
        assert.equal(diagrams.find(d => d.diagramType === 'stm')?.diagramKind, DiagramKind.StateMachine);
        assert.equal(decomp.diagramKind, DiagramKind.Tree);
        assert.equal(interconnect.diagramKind, DiagramKind.InternalBlock);
        const context = diagrams.find(d => d.id === 'VIEW-CTX-101');
        assert.equal(context.viewDefinition, 'MemoContextView');
        assert.equal(context.diagramKind, DiagramKind.Context);
        assert.deepEqual(context.relationshipTypes, ['InteractsInContext']);
        const links = project.model.relationships.filter(edge => edge.type.toLowerCase() === 'interactsincontext'
            && edge.targetId === context.properties.subjectElement);
        assert.equal(links.length, 9);
        assert.deepEqual(new Set(context.elementIds), new Set([context.properties.subjectElement, ...links.map(edge => edge.sourceId)]));
        for (const link of links) {
            assert.ok(Object.values(ContextSide).includes(link.attributes.contextSide.split('::').pop().replaceAll("'", '')));
            assert.ok(link.attributes.interactionLabel);
        }

        const browser = diagrams.find(d => d.name === 'GPCA_FunctionBrowserView');
        assert.ok(browser);
        assert.equal(browser.viewKind, 'browser');
    });
});

describe('GPCA bundle pack round-trip (DD-3)', () => {
    it('packs a private .memo-bundle and extracts every source SysML file byte-identically', () => {
        const architectBin = join(REPO_ROOT, 'node_modules', '.bin', 'memo-architect');
        const scratch = copyProjectToScratch('memo-gpca-pack-');
        const extractDir = mkdtempSync(join(tmpdir(), 'memo-gpca-extract-'));
        try {
            execFileSync(architectBin, ['pack'], { cwd: scratch, stdio: 'pipe' });
            const bundlePath = join(scratch, 'gpca-pump.memo-bundle');
            assert.equal(existsSync(bundlePath), true, 'expected gpca-pump.memo-bundle');
            assert.equal(existsSync(join(scratch, 'gpca-pump.kpar')), false, 'must never produce a .kpar');

            execSync(`gunzip -c "${bundlePath}" | tar xf -`, { cwd: extractDir });
            const manifest = JSON.parse(readFileSync(join(extractDir, 'manifest.json'), 'utf8'));
            assert.equal(manifest.format, 'memo-bundle');

            const sourceFiles = [
                ...collectSysmlFiles(join(scratch, 'model')),
                ...collectSysmlFiles(join(scratch, 'methodology')),
            ];
            const manifestSysml = manifest.files.filter(f => f.endsWith('.sysml'));
            assert.equal(manifestSysml.length, sourceFiles.length);
            assert.ok(sourceFiles.length >= 10);

            for (const src of sourceFiles) {
                const rel = relative(scratch, src);
                assert.ok(manifestSysml.includes(rel), `manifest missing ${rel}`);
                assert.equal(
                    readFileSync(join(extractDir, rel)).equals(readFileSync(src)),
                    true,
                    `round-trip diff in ${rel}`,
                );
            }
        } finally {
            rmSync(scratch, { recursive: true, force: true });
            rmSync(extractDir, { recursive: true, force: true });
        }
    });
});
