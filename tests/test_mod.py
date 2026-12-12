import unittest, re, json
from pathlib import Path
from lupa.lua51 import LuaRuntime
ROOT=Path(__file__).resolve().parents[1]
LUA=ROOT/'mod/TrailLedger/42/media/lua'
class ModTests(unittest.TestCase):
    def test_policy_in_lua51(self):
        lua=LuaRuntime(); lua.globals().arg=lua.table_from({1:str(LUA/'shared/TrailLedger/Policy.lua')})
        lua.execute((ROOT/'tests/test_policy.lua').read_text())
    def test_all_lua_parses_as_51(self):
        lua=LuaRuntime(); compile=lua.eval('function(s) local f,e=loadstring(s); if not f then error(e) end return true end')
        for path in LUA.rglob('*.lua'):
            self.assertTrue(compile(path.read_text(encoding='utf-8')))
    def test_translations_cover_ui(self):
        folder=LUA/'shared/Translate'; languages=[]
        for language in ['EN','PTBR']:
            data=json.loads((folder/language/'UI.json').read_text(encoding='utf-8-sig'))
            languages.append(set(data))
        self.assertEqual(*languages)
        code=(LUA/'client/TrailLedger/Window.lua').read_text()
        required=set('UI_TrailLedger_'+s for s in re.findall(r"T\('([^']+)'\)",code))
        required.update('UI_TrailLedger_'+k for k in ['bandages','batteries','nails','cans'])
        self.assertTrue(required<=languages[0],required-languages[0])
    def test_saves_are_namespaced_and_scan_is_read_only(self):
        code=(LUA/'client/TrailLedger/Window.lua').read_text()
        self.assertIn('getModData().TheRevdaTrailLedger',code)
        for forbidden in ['AddItem(', 'Remove(', 'setCondition(', 'sendClientCommand(']: self.assertNotIn(forbidden,code)
    def test_build42_layout(self):
        self.assertTrue((ROOT/'mod/TrailLedger/common').is_dir())
        self.assertIn('id=TheRevdaTrailLedger',(ROOT/'mod/TrailLedger/42/mod.info').read_text())
