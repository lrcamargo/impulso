import assert from 'node:assert/strict';
import {planDeliveryLinkCopy} from '../src/delivery-link-copy.js';
const one='team-1',two='team-2';
assert.deepEqual(planDeliveryLinkCopy({delivery_destination_mode:'all',delivery_destination_url:'https://drive.google.com/pasta'},[one]),{mode:'all',url:'https://drive.google.com/pasta'});
assert.deepEqual(planDeliveryLinkCopy({delivery_destination_mode:'group',delivery_group_links:{[one]:'https://drive.google.com/um',[two]:'https://drive.google.com/dois',other:'https://drive.google.com/outro'}},[one,two]),{mode:'group',links:{[one]:'https://drive.google.com/um',[two]:'https://drive.google.com/dois'}});
assert.deepEqual(planDeliveryLinkCopy({delivery_destination_mode:'group',delivery_group_links:{[one]:'https://drive.google.com/um',[two]:''}},[one,two]),{mode:'group',links:{[one]:'https://drive.google.com/um'}});
for(const source of [null,{delivery_destination_mode:'all',delivery_destination_url:'javascript:alert(1)'},{delivery_destination_mode:'all',delivery_destination_url:'http://drive.google.com/x'},{delivery_destination_mode:'all',delivery_destination_url:'https://a@b.test'},{delivery_destination_mode:'group',delivery_group_links:{other:'https://x.test'}},{delivery_destination_mode:'group',delivery_group_links:{[one]:'not-url'}},{delivery_destination_mode:'invalid'}])assert.throws(()=>planDeliveryLinkCopy(source,[one]));
console.log('Cópia de links: turma, grupos correspondentes, vazios e entradas inválidas testados.');
