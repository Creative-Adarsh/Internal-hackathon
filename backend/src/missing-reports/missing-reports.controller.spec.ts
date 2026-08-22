import { Test, TestingModule } from '@nestjs/testing';
import { MissingReportsController } from './missing-reports.controller';
import { MissingReportsService } from './missing-reports.service';

describe('MissingReportsController', () => {
  let controller: MissingReportsController;

  beforeEach(async () => {
    const module: TestingModule = await Test.createTestingModule({
      controllers: [MissingReportsController],
      providers: [MissingReportsService],
    }).compile();

    controller = module.get<MissingReportsController>(MissingReportsController);
  });

  it('should be defined', () => {
    expect(controller).toBeDefined();
  });
});
