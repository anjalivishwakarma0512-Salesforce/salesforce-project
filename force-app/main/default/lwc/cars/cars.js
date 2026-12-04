import { LightningElement, api, track } from 'lwc';
import OmniscriptBaseMixin from 'omnistudio/omniscriptBaseMixin';

export default class Cars extends OmniscriptBaseMixin(LightningElement) {
    @api omniJsonData;
    // this.omniJsonData.AvailableCars
    @track avCars = [];

    connectedCallback() {
        console.log(this.omniJsonData);
        console.log(JSON.stringify(this.omniJsonData));

        this.avCars = this.omniJsonData.AvailableCars;
        console.log("avCars==========>>>>>",JSON.stringify(this.avCars));
    }
}