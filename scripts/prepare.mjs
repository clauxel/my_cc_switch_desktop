import fs from 'node:fs';
import path from 'node:path';
import assert from 'node:assert/strict';
const config={bundle:{createUpdaterArtifacts:false,resources:{'../LICENSE':'LICENSE','../DISTRIBUTION.md':'DISTRIBUTION.md'}}};
if(process.platform==='darwin') config.bundle.macOS={signingIdentity:'-'};
fs.copyFileSync('README.md','source/DISTRIBUTION.md');
if(process.platform==='win32'){
  // Tauri's generated resource components use file key paths, which are invalid
  // in the upstream per-user MSI. Give these two documents explicit HKCU key paths.
  config.bundle.resources={};
  config.bundle.windows={wix:{template:'wix/distribution-main.wxs'}};
  let template=fs.readFileSync('source/src-tauri/wix/per-user-main.wxs','utf8');
  const escapeXml=value=>value.replaceAll('&','&amp;').replaceAll('"','&quot;').replaceAll('<','&lt;').replaceAll('>','&gt;');
  // Stable explicit GUIDs are required for file components with registry key paths.
  const files=[['DistributionLicense','LICENSE','A2A5828F-E5D6-55CE-8079-AB13F5F0A8AA'],['DistributionNotice','DISTRIBUTION.md','4C70390E-94E2-5FEB-9ECB-8F9D20D1F479']];
  const components=files.map(([id,file,guid])=>`<Component Id="${id}" Guid="${guid}" Win64="$(var.Win64)">
    <File Id="${id}File" Source="${escapeXml(path.resolve('source',file))}" Name="${file}" KeyPath="no" />
    <RegistryValue Root="HKCU" Key="Software\\{{manufacturer}}\\{{product_name}}" Name="${id}" Type="integer" Value="1" KeyPath="yes" />
  </Component>`).join('\n');
  for(const anchor of ['{{resources}}','<ComponentRef Id="RegistryEntries"/>'])assert.equal(template.split(anchor).length-1,1,'Expected unique template anchor');
  template=template.replace('{{resources}}','{{resources}}\n'+components);
  template=template.replace('<ComponentRef Id="RegistryEntries"/>','<ComponentRef Id="RegistryEntries"/>\n'+files.map(([id])=>`<ComponentRef Id="${id}"/>`).join('\n'));
  fs.writeFileSync('source/src-tauri/wix/distribution-main.wxs',template);
}
fs.writeFileSync('source/src-tauri/distribution.conf.json',JSON.stringify(config,null,2));
