import { LightningElement } from 'lwc';
import MESSAGE_LABEL from '@salesforce/label/c.Message';

export default class MultilingualMessage extends LightningElement {
    label = {
        message: MESSAGE_LABEL
    };
}