/* TerraFund workspace · Ethereum via ethers.js v6 */
const ADDRESSES = {
  NGORegistry: "0x84fF2d2Cfa3FFF5c5C66ad9DA67C60696e616D23",
  CampaignManager: "0xc2CE729A445ffbCC7D31AD55DCd8b4c516AE73D3",
  DonationVault: "0x7F6055f0222aA75954Ac5aA2BB31E318bB3520D0",
  FundAllocation: "0x1A3FD50204D850E444C50Ff8d4C0A249Ea6D9547",
  ResourceRegistry: "0xebA874Fb7f91B53BD278dcF588B630fFCeb8D6C2",
  VolunteerRegistry: "0x3640730567a294EBBDd555bC8a69FF2EE4976a1C"
};
const ABI = {
  NGORegistry: [
    "function getNGO(address) view returns (address,string,bytes32,uint8,bool,uint256)",
    "function governmentAddress() view returns (address)",
    "function registryNGO(string,address,bytes32)",
    "function updateRegistryNGO(string,bytes32,address)",
    "function setNGOVerficationOfInput(address)",
    "function setFinalVerfication(address,uint8)",
    "function setNGOActive(address)"
  ],
  CampaignManager: [
    "function getCampaign(bytes32) view returns (tuple(bytes32 campaignId,address addressOfNGO,string campaignName,bytes32 description,uint256 targetedRevenue,uint256 campaignStartingTime,uint256 campaignEndingTime,uint256 campaignBlockTime,bool statusOfCampign,uint256 balanceAmount))",
    "function createCampaign(string,bytes32,uint256,uint256,uint256)",
    "function setCampaignStatus(bytes32)"
  ],
  DonationVault: ["function donate(bytes32,uint256) payable"],
  VolunteerRegistry: [
    "function getVolunteer(address) view returns (tuple(address volunteerAddress,bytes32 volunteerId,bool registrationStatus))",
    "function registerVolunteer()", "function createOpportunity(bytes32,uint256) returns (bytes32)",
    "function getOpportunity(bytes32) view returns (tuple(bytes32 opportunityId,address addressOfNGO,bytes32 description,uint256 requiredNumberOfParticipants,bool status))",
    "function opportunityIds(uint256) view returns (bytes32)",
    "function joinOpportunity(bytes32)", "function joinedOpportunity(bytes32,address) view returns (bool)"
  ],
  ResourceRegistry: [
    "function registerResource(string,uint256,uint256,bytes32)",
    "function getResource(bytes32) view returns (tuple(bytes32 resourceId,address addressOfNGO,string nameOfResource,uint256 quantityOfResource,uint256 uintOfMeasurement,bool statusOfResource,bytes32 documentReference))"
  ],
  FundAllocation: [
    "function proposeAllocation(bytes32,address,uint256,bytes32)",
    "function getAllocation(bytes32) view returns (tuple(bytes32 allocationId,bytes32 campaignId,address addressOfNGO,address recipientWalletAddress,uint256 proposedAmount,bytes32 documentReference,uint8 fundAllocationStatus))"
  ]
};
const icons = {
  overview:'<rect x="3" y="3" width="7" height="7" rx="1.5"/><rect x="14" y="3" width="7" height="7" rx="1.5"/><rect x="3" y="14" width="7" height="7" rx="1.5"/><rect x="14" y="14" width="7" height="7" rx="1.5"/>',
  campaigns:'<path d="M4 20V5l13-2v12L4 17m0-8 13-3m-9 11 2 4"/>',
  organizations:'<path d="M3 21h18M5 21V9l7-5 7 5v12M9 12h1m4 0h1m-6 4h1m4 0h1M10 21v-3h4v3"/>',
  volunteering:'<path d="M16 21v-2a4 4 0 0 0-4-4H8a4 4 0 0 0-4 4v2m16 0v-2a4 4 0 0 0-3-3.9"/><circle cx="10" cy="7" r="4"/><path d="M17 3.1a4 4 0 0 1 0 7.8"/>',
  resources:'<path d="m3 8 9-5 9 5-9 5-9-5Zm0 0v9l9 5 9-5V8m-9 5v9"/>',
  allocations:'<path d="M4 7h15m-4-4 4 4-4 4M20 17H5m4-4-4 4 4 4"/>',
  wallet:'<path d="M20 8V5H5a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h15v-5M3 8h17v3h-4a2.5 2.5 0 0 0 0 5h5v-5h-5"/><path d="M16 13.5h.1"/>',
  chart:'<path d="M4 20h16M6 16v-5m6 5V7m6 9V3"/>',
  heart:'<path d="M20.5 8.5c0 4.5-8.5 11-8.5 11S3.5 13 3.5 8.5a4.5 4.5 0 0 1 8.5-2 4.5 4.5 0 0 1 8.5 2Z"/>',
  plus:'<path d="M12 5v14M5 12h14"/>',
  layers:'<path d="m3 8 9-5 9 5-9 5-9-5Zm0 5 9 5 9-5M3 18l9 5 9-5"/>'
};
function icon(name) {
  return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">'+(icons[name]||icons.layers)+'</svg>';
}
const pages = {overview:"Overview",campaigns:"Campaigns",organizations:"Organizations",volunteering:"Volunteering",resources:"Resources",allocations:"Allocations"};
const $ = id => document.getElementById(id);
const esc = value => String(value ?? "").replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const short = v => v ? v.slice(0,6)+"…"+v.slice(-4) : "";
const ZERO = "0x0000000000000000000000000000000000000000";
let account = "", chain = "", page = "overview", records = {}, toastTimer;
const groups = ["campaigns","organizations","volunteering","resources","allocations"];
for (const g of groups) {
  try { records[g] = JSON.parse(localStorage.getItem("terrafund."+g) || "[]"); }
  catch { records[g] = []; }
  if (!Array.isArray(records[g])) records[g] = [];
}
function save(group, id) {
  if (!records[group].includes(id)) records[group].push(id);
  localStorage.setItem("terrafund."+group,JSON.stringify(records[group]));
}
function toast(message) {
  $("toast").textContent = message; $("toast").style.display="block";
  clearTimeout(toastTimer); toastTimer=setTimeout(()=>$("toast").style.display="none",5000);
}
function art() {
  return `<svg class="hero-art" viewBox="0 0 360 270" fill="none" aria-hidden="true">
    <defs><radialGradient id="globe"><stop stop-color="#a4cb8b"/><stop offset="1" stop-color="#6eaa78"/></radialGradient><clipPath id="sphere"><circle cx="200" cy="134" r="91"/></clipPath></defs>
    <circle cx="200" cy="134" r="116" stroke="#a9d09a" stroke-opacity=".25" stroke-dasharray="3 6"/>
    <circle cx="200" cy="134" r="105" stroke="#a9d09a" stroke-opacity=".3"/>
    <circle cx="200" cy="134" r="91" fill="url(#globe)"/>
    <g clip-path="url(#sphere)" stroke="#315f49" stroke-opacity=".42" stroke-width="1.2">
      <ellipse cx="200" cy="134" rx="35" ry="91"/><ellipse cx="200" cy="134" rx="68" ry="91"/>
      <path d="M200 43v182M108 134h184M115 99q85 30 170 0M115 169q85-30 170 0M135 68q65 27 130 0M135 200q65-27 130 0"/>
    </g>
    <g fill="#d5ed99" stroke="#315d42" stroke-width="1.2" stroke-linejoin="round">
      <path d="m134 82 20-19 27-5 8 11-11 14-18 3-6 14-17 4-8-9Z"/>
      <path d="m151 109 21 4 13 15-5 17-12 12-6 26-10-13-4-22-10-18Z"/>
      <path d="m207 68 18-9 28 10 14 15-10 12-19-2-10 12-18-6-11-11Z"/>
      <path d="m210 107 18 2 13 16-4 21-12 21-10-8-5-25-10-13Z"/>
      <path d="m253 154 19 3 9 12-12 10-19-4-5-12Z"/>
    </g>
    <ellipse cx="200" cy="134" rx="137" ry="48" transform="rotate(-28 200 134)" stroke="#d5ed99" stroke-opacity=".8" stroke-width="1.5"/>
    <g fill="#d5ed99"><circle cx="81" cy="169" r="4"/><circle cx="286" cy="52" r="4"/><circle cx="313" cy="122" r="3"/><circle cx="109" cy="48" r="2"/></g>
    <g stroke="#cde99e" stroke-width="1.5" stroke-linecap="round"><path d="M307 73v12m-6-6h12M96 211v10m-5-5h10"/></g>
  </svg>`;
}
function navigate(next) {
  if (!pages[next]) next="overview";
  page=next; $("crumb-current").textContent=pages[page];
  $("navigation").innerHTML=Object.entries(pages).map(([key,label])=>`<button class="nav-item ${key===page?"active":""}" data-page="${key}" ${key===page?'aria-current="page"':""}>${icon(key)}${label}</button>`).join("");
  $("sidebar").classList.remove("open"); render();
}
function go(next) { if(location.hash.slice(1)===next) navigate(next); else location.hash=next; }
function empty(title, text, symbol="campaigns", button="") {
  return `<div class="panel empty"><span class="empty-icon">${icon(symbol)}</span><div><h3>${title}</h3><p>${text}</p></div>${button}</div>`;
}
function overview() {
  const stats=[["campaigns","Campaigns saved","campaigns"],["organizations","Organizations saved","organizations"],["volunteering","Opportunities saved","volunteering"]];
  return `<div class="page-heading"><div><h1>Workspace overview</h1><p>Your hub for transparent NGO activity on Ethereum.</p></div></div>
    <section class="hero"><div class="hero-copy"><span class="hero-tag">NGO NETWORK</span><h2>Funding impact,<br>on chain.</h2><p>Explore campaigns, support causes and coordinate volunteers in one workspace.</p>
    <div class="hero-actions"><button class="primary" data-page="campaigns">Explore campaigns <span>→</span></button><button class="secondary" data-action="registerNGO">Register NGO</button></div></div>${art()}</section>
    <div class="stats">${stats.map(([key,label,sym])=>`<div class="stat"><span class="stat-icon">${icon(sym)}</span><div><div class="stat-name">${label}</div><div class="stat-value">${records[key].length}</div><div class="stat-note">In this workspace</div></div></div>`).join("")}</div>
    <div class="section-head"><div><div class="section-kicker">CAMPAIGN ACTIVITY</div><h2>Recent campaigns</h2></div><button class="secondary" data-page="campaigns">View all →</button></div>
    ${records.campaigns.length ? '<div id="recent-records" class="record-grid"></div>' : empty("No campaigns saved yet","Load a campaign ID or create one with a verified NGO wallet.","campaigns",'<button class="secondary" data-action="load-campaigns">Load campaign</button>')}
    <div class="quick-grid"><button class="quick" data-page="volunteering"><span class="stat-icon">${icon("volunteering")}</span><span><strong>Volunteer workspace</strong><small>Register and join opportunities</small></span><span class="arrow">→</span></button>
    <button class="quick" data-page="organizations"><span class="stat-icon">${icon("organizations")}</span><span><strong>Organization registry</strong><small>Manage NGO registration</small></span><span class="arrow">→</span></button></div>`;
}
const config = {
  campaigns:["Campaigns","Explore campaigns and support verified NGO initiatives.","createCampaign","Create campaign","Campaign ID (0x…)"],
  organizations:["Organizations","Register and look up NGO profiles on Sepolia.","registerNGO","Register NGO","Wallet address (0x…)"],
  volunteering:["Volunteering","Discover opportunities and manage your volunteer profile.","createOpportunity","Create opportunity","Opportunity ID (0x…)"],
  resources:["Resources","Register and review NGO resources.","createResource","Register resource","Resource ID (0x…)"],
  allocations:["Allocations","Review proposed campaign funding allocations.","proposeAllocation","Propose allocation","Allocation ID (0x…)"]
};
function listing() {
  const [title,desc,action,label,placeholder]=config[page];
  return `<div class="page-heading"><div><h1>${title}</h1><p>${desc}</p></div><button class="primary" data-action="${action}">${icon("plus")}${label}</button></div>
  ${page==="organizations"?'<div class="toolbar"><button class="secondary" data-action="requestVerification">Request verification</button><button class="secondary" data-action="reviewNGO">Government review</button><button class="secondary" data-action="activateNGO">Activate NGO</button></div>':""}
  ${page==="volunteering"?'<div class="toolbar"><button class="secondary" data-action="registerVolunteer">Register as volunteer</button><button class="secondary" data-action="discover">Load available opportunities</button></div>':""}
  <div class="panel"><div class="section-kicker">LOOK UP ON CHAIN</div><form id="lookup" class="inline-form"><input class="inline-input" aria-label="${placeholder}" placeholder="${placeholder}" required><button class="primary">Load</button></form>
  <p class="hint">Loaded records are saved in this browser for quick access.</p></div>
  <div class="section-head" style="margin-top:27px"><div><div class="section-kicker">WORKSPACE</div><h2>Saved ${title.toLowerCase()}</h2></div></div>
  <div id="records-list" class="record-grid"></div>`;
}
function render() {
  $("content").innerHTML=page==="overview"?overview():listing();
  if ($("lookup")) $("lookup").onsubmit=async e=>{
    e.preventDefault(); const id=e.currentTarget.querySelector("input").value.trim();
    try { await readRecord(page,id); save(page,id); render(); toast("Record loaded"); }
    catch(err){toast(message(err));}
  };
  if(page==="overview" && $("recent-records")) fill("campaigns",$("recent-records"),records.campaigns.slice(-2).reverse());
  if($("records-list")) fill(page,$("records-list"),[...records[page]].reverse());
}
function message(e) { return e?.shortMessage || e?.reason || e?.message || "Something went wrong."; }
function provider() {
  if(!window.ethereum) throw Error("Install an Ethereum wallet to connect and read Sepolia data.");
  return new ethers.BrowserProvider(window.ethereum);
}
async function reader(name) {
  const p=provider(); const n=await p.getNetwork();
  if(n.chainId!==11155111n) throw Error("Switch your wallet to Sepolia to load records.");
  return new ethers.Contract(ADDRESSES[name].toLowerCase(),ABI[name],p);
}
async function writer(name) {
  await connect();
  const p=provider(), s=await p.getSigner();
  return new ethers.Contract(ADDRESSES[name].toLowerCase(),ABI[name],s);
}
async function connect() {
  if(!window.ethereum) throw Error("No Ethereum wallet found. Install a browser wallet to continue.");
  const accounts=await window.ethereum.request({method:"eth_requestAccounts"});
  if(!accounts.length) throw Error("No wallet account selected.");
  let id=await window.ethereum.request({method:"eth_chainId"});
  if(id!=="0xaa36a7") {
    await window.ethereum.request({method:"wallet_switchEthereumChain",params:[{chainId:"0xaa36a7"}]});
    id=await window.ethereum.request({method:"eth_chainId"});
  }
  if(id!=="0xaa36a7") throw Error("Please switch to Sepolia.");
  account=accounts[0]; chain=id; walletLabel(); return account;
}
function walletLabel(){ $("wallet-label").textContent=account?short(account):"Connect wallet"; }
const eth = n => ethers.formatEther(n);
function date(n){return new Date(Number(n)*1000).toLocaleDateString(undefined,{year:"numeric",month:"short",day:"numeric"});}
async function readRecord(group,id) {
  if(group==="organizations") {
    if(!ethers.isAddress(id)) throw Error("Enter a valid wallet address.");
    const r=await (await reader("NGORegistry")).getNGO(id);
    if(r[0]===ZERO) throw Error("No NGO registered at this address.");
    return {title:r[1],badge:r[4]?"Active": ["Registered","Verified","Pending","Rejected"][Number(r[3])],lines:[short(r[0]),"Registered "+date(r[5])]};
  }
  if(!ethers.isHexString(id,32)) throw Error("Enter a 32 byte ID beginning with 0x.");
  if(group==="campaigns") {
    const r=await (await reader("CampaignManager")).getCampaign(id);
    if(r.campaignId===ethers.ZeroHash) throw Error("Campaign not found.");
    return {title:r.campaignName,badge:r.statusOfCampign?"Active":"Draft",lines:[eth(r.balanceAmount)+" / "+eth(r.targetedRevenue)+" ETH raised",date(r.campaignStartingTime)+" – "+date(r.campaignEndingTime),"NGO "+short(r.addressOfNGO)],action:r.statusOfCampign?"donate":"activateCampaign"};
  }
  if(group==="volunteering") {
    const r=await (await reader("VolunteerRegistry")).getOpportunity(id);
    if(r.opportunityId===ethers.ZeroHash) throw Error("Opportunity not found.");
    return {title:"Volunteer opportunity",badge:r.status?"Open":"Closed",lines:["Reference "+short(r.description),r.requiredNumberOfParticipants+" participants requested","NGO "+short(r.addressOfNGO)],action:r.status?"joinOpportunity":""};
  }
  if(group==="resources") {
    const r=await (await reader("ResourceRegistry")).getResource(id);
    if(r.resourceId===ethers.ZeroHash) throw Error("Resource not found.");
    return {title:r.nameOfResource,badge:r.statusOfResource?"Active":"Inactive",lines:["Quantity "+r.quantityOfResource,"Measurement code "+r.uintOfMeasurement,"NGO "+short(r.addressOfNGO)]};
  }
  const r=await (await reader("FundAllocation")).getAllocation(id);
  if(r.allocationId===ethers.ZeroHash) throw Error("Allocation not found.");
  return {title:eth(r.proposedAmount)+" ETH allocation",badge:["Pending","Approved","Rejected","Released"][Number(r.fundAllocationStatus)],lines:["Campaign "+short(r.campaignId),"Recipient "+short(r.recipientWalletAddress)]};
}
async function fill(group,el,ids) {
  if(!ids.length){el.innerHTML=empty("No saved records","Load an ID above to get started.",group);return;}
  el.innerHTML='<p class="hint">Loading records from Sepolia…</p>';
  const results=await Promise.all(ids.map(async id=>{
    try {
      const r=await readRecord(group,id);
      return `<article class="panel record"><span class="badge">${esc(r.badge)}</span><h3>${esc(r.title)}</h3>${r.lines.map(l=>`<p>${esc(l)}</p>`).join("")}<p class="record-id">${esc(id)}</p>
      <div class="record-actions">${r.action?`<button class="primary" data-action="${r.action}" data-id="${esc(id)}">${({donate:"Donate",activateCampaign:"Activate",joinOpportunity:"Join opportunity"})[r.action]}</button>`:""}<button class="remove-record" data-action="remove" data-id="${esc(id)}" data-group="${group}">Remove</button></div></article>`;
    } catch(e) {return `<article class="panel record"><h3>Saved record</h3><p class="record-id">${esc(id)}</p><p>${esc(message(e))}</p><button class="secondary" data-action="remove" data-id="${esc(id)}" data-group="${group}">Remove from workspace</button></article>`;}
  }));
  el.innerHTML=results.join("");
}

const field = (key,label,type="text",hint="") => ({key,label,type,hint});
const refField = field("ref","Document reference","text","Enter a 32 byte hex reference or text to hash locally. Do not enter private documents.");
const idField = field("id","Record ID","text","A 32 byte hex ID beginning with 0x.");
const addressField = field("address","Wallet address","text");
const forms = {
  registerNGO:{title:"Register NGO",fields:[field("name","Organization name"),addressField,refField]},
  requestVerification:{title:"Request NGO verification",fields:[addressField]},
  reviewNGO:{title:"Review NGO",fields:[addressField,field("decision","Decision","select")]},
  activateNGO:{title:"Activate NGO",fields:[addressField]},
  createCampaign:{title:"Create campaign",fields:[field("name","Campaign name"),refField,field("amount","Funding target (ETH)","decimal"),field("start","Start date","date"),field("end","End date","date")]},
  activateCampaign:{title:"Activate campaign",fields:[idField]},
  donate:{title:"Support campaign",fields:[idField,field("amount","Donation amount (ETH)","decimal")]},
  registerVolunteer:{title:"Register as volunteer",fields:[]},
  createOpportunity:{title:"Create opportunity",fields:[refField,field("count","Participants needed","number")]},
  joinOpportunity:{title:"Join opportunity",fields:[idField]},
  createResource:{title:"Register resource",fields:[field("name","Resource name"),field("quantity","Quantity","number"),field("measurement","Measurement code","number"),refField]},
  proposeAllocation:{title:"Propose allocation",fields:[field("campaign","Campaign ID"),addressField,field("amount","Proposed amount (ETH)","decimal"),refField]}
};
function openForm(action,id="") {
  const f=forms[action]; if(!f)return;
  $("modal-title").textContent=f.title;
  $("modal-body").innerHTML=`<form id="action-form">
    ${f.fields.map(({key,label,type,hint})=>`<div class="field"><label for="f-${key}">${label}</label>
      ${type==="select"?'<select class="inline-input" id="f-decision" name="decision"><option value="1">Approve</option><option value="3">Reject</option></select>':
      `<input id="f-${key}" name="${key}" type="${type==="decimal"?"text":type}" ${type==="decimal"?'inputmode="decimal"':""} ${type==="number"?'min="0" step="1"':""} value="${esc(key==="id"?id:key==="address" && action==="registerNGO"?account:"")}" required>`}
      ${hint?`<small>${hint}</small>`:""}</div>`).join("")}
    <p class="hint">Transactions use Sepolia ETH for gas. Review the request in your wallet.</p>
    <div class="form-error" id="form-error" role="alert"></div><button class="primary submit" type="submit">${f.title}</button></form>`;
  $("modal").showModal();
  $("action-form").onsubmit=async e=>{
    e.preventDefault(); const form=e.currentTarget, btn=form.querySelector("button");
    const v=Object.fromEntries(new FormData(form)); btn.disabled=true; btn.textContent="Waiting for wallet…";
    $("form-error").textContent="";
    try {
      await transact(action,v,()=>{btn.textContent="Confirming transaction…";});
      $("modal").close(); render(); toast("Transaction confirmed on Sepolia.");
    } catch(err) { $("form-error").textContent=message(err); }
    finally {btn.disabled=false;btn.textContent=f.title;}
  };
}
function bytesRef(s) {
  if(ethers.isHexString(s,32)) return s;
  if(s.startsWith("0x")) throw Error("Hex references must contain exactly 32 bytes.");
  return ethers.id(s);
}
function validId(s) { if(!ethers.isHexString(s,32)) throw Error("Enter a valid 32 byte ID."); return s; }
function validAddress(s) { if(!ethers.isAddress(s) || s.toLowerCase()===ZERO) throw Error("Enter a valid wallet address."); return s; }
function amount(s) { const n=ethers.parseEther(s); if(n<=0n)throw Error("Amount must be greater than zero."); return n; }
function integer(s,positive=true) {
  if(!/^\d+$/.test(s))throw Error("Enter a whole number.");
  const n=BigInt(s); if(positive && n===0n)throw Error("Value must be greater than zero."); return n;
}
async function transact(action,v,confirming) {
  let c,tx,derive;
  if(action==="registerNGO") {
    const a=validAddress(v.address), r=bytesRef(v.ref);
    c=await writer("NGORegistry"); tx=await c.registryNGO(v.name,a,r); derive=()=>save("organizations",a);
  } else if(action==="requestVerification") {
    c=await writer("NGORegistry"); tx=await c.setNGOVerficationOfInput(validAddress(v.address));
  } else if(action==="reviewNGO") {
    c=await writer("NGORegistry"); tx=await c.setFinalVerfication(validAddress(v.address),Number(v.decision));
  } else if(action==="activateNGO") {
    c=await writer("NGORegistry"); tx=await c.setNGOActive(validAddress(v.address));
  } else if(action==="createCampaign") {
    const start=Math.floor(new Date(v.start+"T00:00:00").getTime()/1000), end=Math.floor(new Date(v.end+"T00:00:00").getTime()/1000);
    if(!Number.isFinite(start)||!Number.isFinite(end)||end<=start)throw Error("End date must follow the start date.");
    const r=bytesRef(v.ref), n=amount(v.amount);
    c=await writer("CampaignManager"); tx=await c.createCampaign(v.name,r,n,start,end);
    derive=async receipt=>{
      const b=await receipt.getBlock();
      save("campaigns",ethers.solidityPackedKeccak256(["string","bytes32","uint256","uint256","uint256","uint256"],[v.name,r,n,start,end,b.timestamp]));
    };
  } else if(action==="activateCampaign") {
    c=await writer("CampaignManager"); tx=await c.setCampaignStatus(validId(v.id));
  } else if(action==="donate") {
    const n=amount(v.amount); c=await writer("DonationVault"); tx=await c.donate(validId(v.id),n,{value:n});
  } else if(action==="registerVolunteer") {
    c=await writer("VolunteerRegistry"); tx=await c.registerVolunteer();
  } else if(action==="createOpportunity") {
    c=await writer("VolunteerRegistry"); tx=await c.createOpportunity(bytesRef(v.ref),integer(v.count));
    derive=async()=>{await discover(false);};
  } else if(action==="joinOpportunity") {
    c=await writer("VolunteerRegistry"); tx=await c.joinOpportunity(validId(v.id));
  } else if(action==="createResource") {
    const q=integer(v.quantity), m=integer(v.measurement,false), r=bytesRef(v.ref);
    c=await writer("ResourceRegistry"); tx=await c.registerResource(v.name,q,m,r);
    derive=async receipt=>{const b=await receipt.getBlock();save("resources",ethers.solidityPackedKeccak256(["string","uint256","uint256","bytes32","uint256"],[v.name,q,m,r,b.timestamp]));};
  } else if(action==="proposeAllocation") {
    const id=validId(v.campaign), a=validAddress(v.address), n=amount(v.amount), r=bytesRef(v.ref);
    c=await writer("FundAllocation"); tx=await c.proposeAllocation(id,a,n,r);
    derive=async receipt=>{const b=await receipt.getBlock();save("allocations",ethers.solidityPackedKeccak256(["bytes32","address","uint256","bytes32","uint256"],[id,a,n,r,b.timestamp]));};
  } else throw Error("Unknown action.");
  confirming(); const receipt=await tx.wait();
  if(derive) {
    try {await derive(receipt);} catch {toast("Confirmed. Load the record by ID to save it.");}
  }
}
async function discover(show=true) {
  const c=await reader("VolunteerRegistry"); let count=0;
  // The contract exposes an indexed public array without a length getter.
  for(let i=0;i<200;i++) {
    let id;
    try {id=await c.opportunityIds(i);} catch(e) {
      if(e.code==="CALL_EXCEPTION")break;
      throw e;
    }
    save("volunteering",id); count++;
  }
  if(show){render();toast("Loaded "+count+" opportunities.");}
}
document.querySelectorAll("[data-icon]").forEach(el=>el.innerHTML=icon(el.dataset.icon));
document.addEventListener("click",async e=>{
  const nav=e.target.closest("[data-page]"); if(nav){go(nav.dataset.page);return;}
  const a=e.target.closest("[data-action]"); if(!a)return;
  const action=a.dataset.action;
  if(action.startsWith("load-")){go(action.slice(5));return;}
  if(action==="remove"){records[a.dataset.group]=records[a.dataset.group].filter(x=>x!==a.dataset.id);localStorage.setItem("terrafund."+a.dataset.group,JSON.stringify(records[a.dataset.group]));render();return;}
  if(action==="discover"){a.disabled=true;try{await discover();}catch(err){toast(message(err));}finally{a.disabled=false;}return;}
  openForm(action,a.dataset.id||"");
});
$("wallet").onclick=async()=>{try{await connect();toast("Wallet connected to Sepolia.");}catch(e){toast(message(e));}};
$("close-modal").onclick=()=>$("modal").close();
$("menu-toggle").onclick=()=>$("sidebar").classList.toggle("open");
window.addEventListener("hashchange",()=>navigate(location.hash.slice(1)));
if(window.ethereum) {
  window.ethereum.on?.("accountsChanged",a=>{account=a[0]||"";walletLabel();});
  window.ethereum.on?.("chainChanged",id=>{chain=id;account="";walletLabel();render();});
}
navigate(location.hash.slice(1));
