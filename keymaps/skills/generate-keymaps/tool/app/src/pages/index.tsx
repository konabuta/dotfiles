import { existsSync } from 'node:fs';
import { join } from 'node:path';
import data from '../inventory.json';
import './style.css';

type Binding = (typeof data.bindings)[number];

function KeySequence({ sequence }: { sequence: string }) {
  const namedKey = /^(?:Space|Backslash|Esc|Escape|Tab|Enter|Return|Backspace|Delete|Insert|Home|End|PageUp|PageDown|Left|Right|Up|Down|F\d{1,2})$/iu;
  const chord = /^(?:Ctrl|Control|Alt|Option|Meta|Shift|Cmd|Command|Super)\+.+$/iu;
  let tokens = sequence.split(/\s+→\s+/u);
  if (tokens.length === 1 && !namedKey.test(sequence) && !chord.test(sequence)) {
    tokens = sequence.match(/<[^>]+>|./gu) ?? [];
  }
  return <span className="sequence" aria-label={sequence}>{tokens.map((token, index) =>
    <kbd key={index}>{token}</kbd>
  )}</span>;
}

export default function Index() {
  const wallpapers = data.wallpapers.filter(picture => existsSync(join(process.cwd(), 'public', picture.url)));
  const groups = new Map<string, Binding[]>();
  for (const binding of data.bindings) {
    if (!groups.has(binding.group)) groups.set(binding.group, []);
    groups.get(binding.group)!.push(binding);
  }
  return <main>
    <title>Neovim keymaps</title>
    <header><h1>Neovim keymaps</h1>{data.leader && <p>Leader = <kbd>{data.leader}</kbd></p>}</header>
    <nav aria-label="Sections">{Array.from(groups.keys(), (title, index) =>
      <a href={'#group-' + index} key={title}>{title}</a>
    )}{wallpapers.length > 0 && <a href="#wallpapers">Wallpapers</a>}</nav>
    {Array.from(groups, ([title, rows], index) => <section key={title} id={'group-' + index}>
      <h2>{title}</h2><div className="scroller"><table><thead><tr><th>Keys</th><th>Action</th><th>Mode / context</th></tr></thead>
      <tbody>{rows.map((row, index) => <tr key={index}><td><KeySequence sequence={row.key}/></td>
        <td>{row.action}</td><td>{row.mode}{row.context !== 'Global' && ' · ' + row.context}</td>
      </tr>)}</tbody></table></div></section>)}
    {wallpapers.length > 0 && <section id="wallpapers"><h2>Wallpapers</h2><div className="downloads">
      {wallpapers.map(picture => <a key={picture.url} href={picture.url} download>
        <strong>{picture.label} · {picture.theme}</strong><small>{picture.width} × {picture.height} · PNG</small>
      </a> )}</div></section>}
  </main>;
}

export const getConfig = async () => ({ render: 'static' } as const);
