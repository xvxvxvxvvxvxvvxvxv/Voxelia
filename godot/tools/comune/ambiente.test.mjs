import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readEnv, engineProblems, stripAnsi } from './ambiente.mjs';

test('legge GODOT_BIN da un file .env anche con spazi e commenti', () => {
  const env = readEnv('# commento\nGODOT_BIN = C:/Giochi/Godot 4.8/godot.exe\n\nALTRO="x=y"\n');
  assert.equal(env.GODOT_BIN, 'C:/Giochi/Godot 4.8/godot.exe');
  assert.equal(env.ALTRO, 'x=y');
});

test('riconosce errori e avvisi del motore con la riga che dice dove', () => {
  const out = 'Godot Engine v4.8\nERROR: No loader found\n   at: _load (core/io/resource_loader.cpp:332)\nWARNING: attento\nSCRIPT ERROR: Parse Error: x\n   at: GDScript::reload (res://a.gd:3)\ntutto bene\n';
  const problems = engineProblems(out);
  assert.equal(problems.length, 3);
  assert.match(problems[0], /No loader found.*resource_loader/);
  assert.match(problems[2], /res:\/\/a\.gd:3/);
});

test('un output pulito non ha problemi', () => {
  assert.deepEqual(engineProblems('Godot Engine v4.8\n\n✓ errore di prova passato\nnessun ERROR: in mezzo alla riga\n'), []);
});

test('toglie i colori del terminale', () => {
  assert.equal(stripAnsi('\u001b[92m[ DONE ]\u001b[39m ok'), '[ DONE ] ok');
});
