import fs from 'node:fs/promises';
const root=new URL('../',import.meta.url);
const order=[["Theme","Theme"],["createAnimation","Animation"],["createFade","Fade"],["createCore","Core"],["createIcons","Icons"],["createNotifications","Notifications"],["attachConfig","Config"],["createNavigation","Navigation"],["createPopovers","Popovers"],["createLifecycle","Lifecycle"],["createInput","InputRouter"],["createComponentContext","ComponentContext"],["bindKeybinds","Keybinds"],["createTooltip","Tooltip"],["createWidget","Widget"],["createPillLayout","PillLayout"],["createWindow","Window"]];
const wrap = source => source.trimEnd().replaceAll('\r\n','\n').split('\n').map(line => line ? '    '+line : '').join('\n');
let bundle='';
for(const [name,file]of order){bundle+='local '+name+' = (function()\n'+wrap(await fs.readFile(new URL('lib/'+file+'.luau',root),'utf8'))+'\nend)()\n';}
bundle+='local Components = {}\n';
for(const name of ['Media','GifDecoder','ImageDecoder','Background','ThemePicker','Toggle','ProgressBar','Slider','Dropdown','Keybind','ColorPicker','Input','Button','Paragraph','Image','Row']){const path=['Media','GifDecoder','ImageDecoder'].includes(name)?'lib/'+name+'.luau':'lib/Components/'+name+'.luau';bundle+='Components.'+name+' = (function()\n'+wrap(await fs.readFile(new URL(path,root),'utf8'))+'\nend)()\n';}
const init=await fs.readFile(new URL('lib/init.luau',root),'utf8');
bundle+=init.slice(init.indexOf('local Reborn = {'));
await fs.writeFile(new URL('src/Reborn.luau',root),bundle);
